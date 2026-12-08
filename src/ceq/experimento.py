"""Orquestração do estudo de simulação.

Experimento A (limites de livro-texto): ARL₀ de cada método com limites
desenhados para ARL₀ = 370 sob dados i.i.d. Mostra a distorção causada pela
estrutura temporal. A checagem do A repete os cenários sem tendência com o
modelo dos resíduos sem o termo de tendência.

Experimento B (limites calibrados): para cada cenário, calibra o limite de cada
método para ARL₀ = 370 num conjunto sob controle, valida o ARL₀ num conjunto
independente e mede o desempenho sob falha (ARL₁, P(RL ≤ 7)).
Nos dois experimentos, a data inicial de cada réplica é sorteada ao longo de um
ano, para que o dia da semana e a posição no mês do início da Fase II variem
entre réplicas.
"""
from __future__ import annotations

from dataclasses import dataclass, field, replace

import numpy as np
import pandas as pd

from .abordagens import ABORDAGENS, padronizar
from .cartas import (
    CARTAS,
    calibrar_limiar,
    comprimento_sequencia,
    estatistica_cusum,
    estatistica_regra_semanal,
    estatistica_shewhart,
    maximo_acumulado,
    resumo_rl,
)
from .falhas import injetar_falha
from .simulacao import ParametrosMetrica, simular

FALHAS_PADRAO = (
    ("degrau", 0.5),
    ("degrau", 1.0),
    ("degrau", 2.0),
    ("degrau", 3.0),
    ("deriva", 0.02),
    ("deriva", 0.05),
    ("deriva", 0.10),
    ("variancia", 1.5),
    ("variancia", 2.0),
    ("variancia", 3.0),
    ("congelamento", 0.0),
)


@dataclass(frozen=True)
class ConfigExperimento:
    n_fase1: int = 365
    horizonte_arl0: int = 4000
    horizonte_arl1: int = 1000
    n_rep: int = 5000
    phis: tuple[float, ...] = (0.0, 0.25, 0.5, 0.75)
    tendencias: tuple[float, ...] = (0.0, 0.0005)  # em log por dia; 0,0005 ≈ 20% ao ano
    k: float = 0.5
    arl0_alvo: float = 370.0
    limiar_regra: float = 0.20
    falhas: tuple[tuple[str, float], ...] = FALHAS_PADRAO
    params_base: ParametrosMetrica = field(default_factory=ParametrosMetrica)
    semente: int = 20261206
    sortear_inicio: bool = True
    dias_sorteio: int = 365


def metodos() -> list[tuple[str, str]]:
    """Lista de (carta, abordagem); a regra semanal entra como ('regra', 'semanal')."""
    return [(c, a) for a in ABORDAGENS for c in CARTAS] + [("regra", "semanal")]


def maximos_por_metodo(y: np.ndarray, grupos, n1: int, k: float) -> dict[tuple[str, str], np.ndarray]:
    """Máximo acumulado da estatística de cada método na Fase II.

    `grupos`: um calendário comum (DataFrame) ou a lista [(índices, calendário)]
    de `SeriesSimuladas.grupos_calendario()`.
    """
    if isinstance(grupos, pd.DataFrame):
        grupos = [(np.arange(y.shape[0]), grupos)]
    saida: dict[tuple[str, str], np.ndarray] = {}
    for abordagem in ABORDAGENS:
        z = np.empty((y.shape[0], y.shape[1] - n1))
        for idx, cal in grupos:
            z[idx] = padronizar(y[idx], cal, n1, abordagem)
        saida[("shewhart", abordagem)] = maximo_acumulado(estatistica_shewhart(z)).astype(np.float32)
        saida[("cusum", abordagem)] = maximo_acumulado(estatistica_cusum(z, k)).astype(np.float32)
    saida[("regra", "semanal")] = maximo_acumulado(estatistica_regra_semanal(y, n1)).astype(np.float32)
    return saida


def _rng(cfg: ConfigExperimento, *chave: int) -> np.random.Generator:
    return np.random.default_rng([cfg.semente, *chave])


def _simular(cfg: ConfigExperimento, params: ParametrosMetrica, n_dias: int, *chave: int, passo: int = 1):
    """Simulação com data inicial sorteada por réplica (em múltiplos de `passo` dias)."""
    desloc = None
    if cfg.sortear_inicio:
        desloc = passo * _rng(cfg, 9, *chave).integers(0, cfg.dias_sorteio // passo, cfg.n_rep)
    return simular(params, n_dias, cfg.n_rep, _rng(cfg, *chave), deslocamentos=desloc)


def _maximos(sim, y, cfg: ConfigExperimento) -> dict[tuple[str, str], np.ndarray]:
    return maximos_por_metodo(y, sim.grupos_calendario(), cfg.n_fase1, cfg.k)


def _calibrar(cfg: ConfigExperimento, params: ParametrosMetrica, i: int) -> dict[tuple[str, str], float]:
    """Limites para ARL₀ = alvo no cenário i."""
    sim = _simular(cfg, params, cfg.n_fase1 + cfg.horizonte_arl0, 2, i, 0)
    return {m: calibrar_limiar(s, cfg.arl0_alvo) for m, s in _maximos(sim, sim.y, cfg).items()}


def limiares_livro(cfg: ConfigExperimento) -> dict[str, float]:
    """Limites para ARL₀ = alvo sob z i.i.d. N(0,1) com parâmetros conhecidos."""
    z = _rng(cfg, 999).standard_normal((cfg.n_rep * 2, cfg.horizonte_arl0))
    return {
        "shewhart": 3.0,  # ARL₀ = 1/0,0027 ≈ 370,4 (resultado exato)
        "cusum": calibrar_limiar(maximo_acumulado(estatistica_cusum(z, cfg.k)), cfg.arl0_alvo),
        "regra": cfg.limiar_regra,
    }


def _linhas(maximos, limiares, base: dict) -> list[dict]:
    linhas = []
    for (carta, abordagem), s_max in maximos.items():
        h = limiares[(carta, abordagem)] if isinstance(next(iter(limiares)), tuple) else limiares[carta]
        rl, cens = comprimento_sequencia(s_max, h)
        linhas.append({**base, "carta": carta, "abordagem": abordagem, "limiar": h, **resumo_rl(rl, cens),
                       "p_ate_365": float((rl <= 365).mean())})
    return linhas


def cenario_referencia(params: ParametrosMetrica) -> ParametrosMetrica:
    """Processo sem tendência, sazonalidade nem autocorrelação (controle do estudo)."""
    return replace(params, tendencia=0.0, efeito_dia_semana=(0.0,) * 7, efeito_fim_de_mes=0.0, phi=0.0)


def _cenarios_a(cfg: ConfigExperimento) -> list[tuple[str, ParametrosMetrica]]:
    cenarios = [("referencia_iid", cenario_referencia(cfg.params_base))]
    cenarios += [
        (f"tend={tend}|phi={phi}", replace(cfg.params_base, phi=phi, tendencia=tend))
        for tend in cfg.tendencias
        for phi in cfg.phis
    ]
    return cenarios


def experimento_a(cfg: ConfigExperimento, limiares: dict[str, float]) -> pd.DataFrame:
    n = cfg.n_fase1 + cfg.horizonte_arl0
    linhas = []
    for i, (nome, params) in enumerate(_cenarios_a(cfg)):
        sim = _simular(cfg, params, n, 1, i)
        base = {"cenario": nome, "tendencia": params.tendencia, "phi": params.phi}
        linhas += _linhas(_maximos(sim, sim.y, cfg), limiares, base)
    return pd.DataFrame(linhas)


def checagem_tendencia(cfg: ConfigExperimento, limiares: dict[str, float]) -> pd.DataFrame:
    """ARL₀ dos resíduos sem tendência no processo, com e sem o termo de tendência no modelo.

    Usa as mesmas réplicas do experimento A (mesmas sementes), de modo que a
    única diferença entre as linhas é o termo de tendência da regressão.
    """
    n1, n = cfg.n_fase1, cfg.n_fase1 + cfg.horizonte_arl0
    linhas = []
    for i, (nome, params) in enumerate(_cenarios_a(cfg)):
        if params.tendencia != 0 or nome == "referencia_iid":
            continue
        sim = _simular(cfg, params, n, 1, i)
        base = {"cenario": nome, "tendencia": params.tendencia, "phi": params.phi}
        for abordagem in ("modelo", "modelo_sem_tendencia"):
            z = np.empty((sim.y.shape[0], n - n1))
            for idx, cal in sim.grupos_calendario():
                z[idx] = padronizar(sim.y[idx], cal, n1, abordagem)
            maximos = {
                ("shewhart", abordagem): maximo_acumulado(estatistica_shewhart(z)),
                ("cusum", abordagem): maximo_acumulado(estatistica_cusum(z, cfg.k)),
            }
            linhas += _linhas(maximos, limiares, base)
    return pd.DataFrame(linhas)


def experimento_b(cfg: ConfigExperimento) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Retorna (limiares calibrados com ARL₀ de validação, desempenho sob falha)."""
    n1 = cfg.n_fase1
    calibracao, desempenho = [], []
    grade = [(tend, phi) for tend in cfg.tendencias for phi in cfg.phis]
    for i, (tend, phi) in enumerate(grade):
        params = replace(cfg.params_base, phi=phi, tendencia=tend)
        base = {"tendencia": tend, "phi": phi}

        # 1. calibração
        limiares = _calibrar(cfg, params, i)

        # 2. validação em amostra independente
        sim = _simular(cfg, params, n1 + cfg.horizonte_arl0, 2, i, 1)
        calibracao += _linhas(_maximos(sim, sim.y, cfg), limiares, base)

        # 3. falhas (mesmo ruído e mesmas datas para todas: números aleatórios comuns)
        sim = _simular(cfg, params, n1 + cfg.horizonte_arl1, 2, i, 2)
        for tipo, magnitude in cfg.falhas:
            y = injetar_falha(sim.media, sim.ruido, n1, tipo, magnitude, params.sigma_x)
            maximos = _maximos(sim, y, cfg)
            desempenho += _linhas(maximos, limiares, {**base, "falha": tipo, "magnitude": magnitude})
    return pd.DataFrame(calibracao), pd.DataFrame(desempenho)
