"""Orquestração do estudo de simulação.

Experimento A (limites de livro-texto): ARL₀ de cada método com limites
desenhados para ARL₀ = 370 sob dados i.i.d. Mostra a distorção causada pela
estrutura temporal.

Experimento B (limites calibrados): para cada φ, calibra o limite de cada
método para ARL₀ = 370 num conjunto sob controle, valida o ARL₀ num conjunto
independente e mede o desempenho sob falha (ARL₁, P(RL ≤ 7)).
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
    estatistica_ewma,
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
    n_rep: int = 2000
    phis: tuple[float, ...] = (0.0, 0.25, 0.5, 0.75)
    tendencias: tuple[float, ...] = (0.0, 0.0005)  # em log por dia; 0,0005 ≈ 20% ao ano
    lam: float = 0.2
    k: float = 0.5
    arl0_alvo: float = 370.0
    limiar_regra: float = 0.20
    falhas: tuple[tuple[str, float], ...] = FALHAS_PADRAO
    params_base: ParametrosMetrica = field(default_factory=ParametrosMetrica)
    semente: int = 20261206


def metodos() -> list[tuple[str, str]]:
    """Lista de (carta, abordagem); a regra semanal entra como ('regra', 'semanal')."""
    return [(c, a) for a in ABORDAGENS for c in CARTAS] + [("regra", "semanal")]


def maximos_por_metodo(y: np.ndarray, cal: pd.DataFrame, n1: int, lam: float, k: float) -> dict[tuple[str, str], np.ndarray]:
    """Máximo acumulado da estatística de cada método na Fase II."""
    saida: dict[tuple[str, str], np.ndarray] = {}
    for abordagem in ABORDAGENS:
        z = padronizar(y, cal, n1, abordagem)
        saida[("shewhart", abordagem)] = maximo_acumulado(estatistica_shewhart(z)).astype(np.float32)
        saida[("ewma", abordagem)] = maximo_acumulado(estatistica_ewma(z, lam)).astype(np.float32)
        saida[("cusum", abordagem)] = maximo_acumulado(estatistica_cusum(z, k)).astype(np.float32)
    saida[("regra", "semanal")] = maximo_acumulado(estatistica_regra_semanal(y, n1)).astype(np.float32)
    return saida


def _rng(cfg: ConfigExperimento, *chave: int) -> np.random.Generator:
    return np.random.default_rng([cfg.semente, *chave])


def limiares_livro(cfg: ConfigExperimento) -> dict[str, float]:
    """Limites para ARL₀ = alvo sob z i.i.d. N(0,1) com parâmetros conhecidos."""
    z = _rng(cfg, 999).standard_normal((cfg.n_rep * 2, cfg.horizonte_arl0))
    return {
        "shewhart": 3.0,  # ARL₀ = 1/0,0027 ≈ 370,4 (resultado exato)
        "ewma": calibrar_limiar(maximo_acumulado(estatistica_ewma(z, cfg.lam)), cfg.arl0_alvo),
        "cusum": calibrar_limiar(maximo_acumulado(estatistica_cusum(z, cfg.k)), cfg.arl0_alvo),
        "regra": cfg.limiar_regra,
    }


def _linhas(maximos, limiares, base: dict) -> list[dict]:
    linhas = []
    for (carta, abordagem), s_max in maximos.items():
        h = limiares[(carta, abordagem)] if isinstance(next(iter(limiares)), tuple) else limiares[carta]
        rl, cens = comprimento_sequencia(s_max, h)
        linhas.append({**base, "carta": carta, "abordagem": abordagem, "limiar": h, **resumo_rl(rl, cens)})
    return linhas


def cenario_referencia(params: ParametrosMetrica) -> ParametrosMetrica:
    """Processo sem tendência, sazonalidade nem autocorrelação (controle do estudo)."""
    return replace(params, tendencia=0.0, efeito_dia_semana=(0.0,) * 7, efeito_fim_de_mes=0.0, phi=0.0)


def experimento_a(cfg: ConfigExperimento, limiares: dict[str, float]) -> pd.DataFrame:
    n1, n = cfg.n_fase1, cfg.n_fase1 + cfg.horizonte_arl0
    cenarios = [("referencia_iid", cenario_referencia(cfg.params_base))]
    cenarios += [
        (f"tend={tend}|phi={phi}", replace(cfg.params_base, phi=phi, tendencia=tend))
        for tend in cfg.tendencias
        for phi in cfg.phis
    ]
    linhas = []
    for i, (nome, params) in enumerate(cenarios):
        sim = simular(params, n, cfg.n_rep, _rng(cfg, 1, i))
        maximos = maximos_por_metodo(sim.y, sim.calendario, n1, cfg.lam, cfg.k)
        base = {"cenario": nome, "tendencia": params.tendencia, "phi": params.phi}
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
        sim = simular(params, n1 + cfg.horizonte_arl0, cfg.n_rep, _rng(cfg, 2, i, 0))
        maximos = maximos_por_metodo(sim.y, sim.calendario, n1, cfg.lam, cfg.k)
        limiares = {m: calibrar_limiar(s, cfg.arl0_alvo) for m, s in maximos.items()}

        # 2. validação em amostra independente
        sim = simular(params, n1 + cfg.horizonte_arl0, cfg.n_rep, _rng(cfg, 2, i, 1))
        maximos = maximos_por_metodo(sim.y, sim.calendario, n1, cfg.lam, cfg.k)
        calibracao += _linhas(maximos, limiares, base)

        # 3. falhas (mesmo ruído para todas: números aleatórios comuns)
        sim = simular(params, n1 + cfg.horizonte_arl1, cfg.n_rep, _rng(cfg, 2, i, 2))
        for tipo, magnitude in cfg.falhas:
            y = injetar_falha(sim.media, sim.ruido, n1, tipo, magnitude, params.sigma_x)
            maximos = maximos_por_metodo(y, sim.calendario, n1, cfg.lam, cfg.k)
            desempenho += _linhas(maximos, limiares, {**base, "falha": tipo, "magnitude": magnitude})
    return pd.DataFrame(calibracao), pd.DataFrame(desempenho)


def experimento_estacionario(cfg: ConfigExperimento, tau: int = 60) -> pd.DataFrame:
    """Falha iniciada após `tau` dias sob controle na Fase II (estado estacionário).

    Usa os mesmos limites calibrados do experimento B (mesmas sementes de
    calibração). Mede o atraso condicional (CED): RL − tau entre as réplicas sem
    alarme falso antes de tau, e reporta a proporção de alarmes falsos antes da falha.
    """
    n1 = cfg.n_fase1
    linhas = []
    grade = [(tend, phi) for tend in cfg.tendencias for phi in cfg.phis]
    for i, (tend, phi) in enumerate(grade):
        params = replace(cfg.params_base, phi=phi, tendencia=tend)
        sim = simular(params, n1 + cfg.horizonte_arl0, cfg.n_rep, _rng(cfg, 2, i, 0))
        maximos = maximos_por_metodo(sim.y, sim.calendario, n1, cfg.lam, cfg.k)
        limiares = {m: calibrar_limiar(s, cfg.arl0_alvo) for m, s in maximos.items()}

        sim = simular(params, n1 + tau + cfg.horizonte_arl1, cfg.n_rep, _rng(cfg, 3, i))
        for tipo, magnitude in cfg.falhas:
            y = injetar_falha(sim.media, sim.ruido, n1 + tau, tipo, magnitude, params.sigma_x)
            for (carta, abordagem), s_max in maximos_por_metodo(y, sim.calendario, n1, cfg.lam, cfg.k).items():
                rl, cens = comprimento_sequencia(s_max, limiares[(carta, abordagem)])
                valido = rl > tau
                atraso = rl[valido] - tau
                linhas.append({
                    "tendencia": tend, "phi": phi, "falha": tipo, "magnitude": magnitude,
                    "carta": carta, "abordagem": abordagem, "tau": tau,
                    "p_alarme_antes": float(1 - valido.mean()),
                    **resumo_rl(atraso, cens[valido]),
                })
    return pd.DataFrame(linhas)


def experimento_congelamento_por_dia(cfg: ConfigExperimento, phi: float = 0.5, tendencia: float = 0.0, tau0: int = 56) -> pd.DataFrame:
    """Congelamento iniciado em cada um dos 7 dias da semana (tau0 … tau0+6).

    O valor reentregue é o do dia anterior ao início; a detecção depende de esse
    dia ser útil ou de fim de semana.
    """
    n1 = cfg.n_fase1
    params = replace(cfg.params_base, phi=phi, tendencia=tendencia)
    i = list(cfg.phis).index(phi) + (len(cfg.phis) if tendencia else 0)
    sim = simular(params, n1 + cfg.horizonte_arl0, cfg.n_rep, _rng(cfg, 2, i, 0))
    limiares = {m: calibrar_limiar(s, cfg.arl0_alvo) for m, s in maximos_por_metodo(sim.y, sim.calendario, n1, cfg.lam, cfg.k).items()}
    sim = simular(params, n1 + tau0 + 7 + cfg.horizonte_arl1, cfg.n_rep, _rng(cfg, 4))
    nomes = ["segunda", "terça", "quarta", "quinta", "sexta", "sábado", "domingo"]
    linhas = []
    for tau in range(tau0, tau0 + 7):
        dia_congelado = int(sim.calendario["dia_semana"].iloc[n1 + tau - 1])
        y = injetar_falha(sim.media, sim.ruido, n1 + tau, "congelamento")
        for (carta, abordagem), s_max in maximos_por_metodo(y, sim.calendario, n1, cfg.lam, cfg.k).items():
            rl, cens = comprimento_sequencia(s_max, limiares[(carta, abordagem)])
            valido = rl > tau
            linhas.append({"phi": phi, "tendencia": tendencia, "dia_congelado": nomes[dia_congelado],
                           "carta": carta, "abordagem": abordagem,
                           "p_alarme_antes": float(1 - valido.mean()),
                           **resumo_rl(rl[valido] - tau, cens[valido])})
    return pd.DataFrame(linhas)
