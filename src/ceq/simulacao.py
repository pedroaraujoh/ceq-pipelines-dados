"""Simulação de métricas diárias de qualidade de um pipeline de dados.

A métrica de referência é o logaritmo do volume diário de linhas carregadas:

    y_t = nível + tendência·t + s(dia da semana) + f·1{fim de mês} + x_t
    x_t = φ·x_{t-1} + a_t,   a_t ~ N(0, σ_a²),   σ_a = σ_x·sqrt(1 - φ²)

O ruído x_t é um AR(1) estacionário com desvio padrão marginal σ_x. Trabalhar
em log torna os efeitos multiplicativos (um degrau de -0,08 em log equivale a
uma queda de cerca de 8% no volume).
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np
import pandas as pd
from scipy.signal import lfilter

# Efeito de dia da semana em log (segunda a domingo): fim de semana com
# volume ~30-36% menor, sexta levemente maior.
EFEITO_DIA_SEMANA = (0.00, 0.02, 0.03, 0.02, 0.05, -0.35, -0.45)


@dataclass(frozen=True)
class ParametrosMetrica:
    """Parâmetros do processo sob controle."""

    nivel: float = float(np.log(1_000_000))  # ~1 milhão de linhas/dia
    tendencia: float = 0.0005  # em log por dia (~20% ao ano)
    efeito_dia_semana: tuple[float, ...] = EFEITO_DIA_SEMANA
    efeito_fim_de_mes: float = 0.15  # ~16% a mais no último dia do mês
    phi: float = 0.5
    sigma_x: float = 0.08  # desvio padrão marginal do ruído (~8% do volume)

    @property
    def sigma_inovacao(self) -> float:
        return self.sigma_x * float(np.sqrt(1.0 - self.phi**2))


def calendario(n_dias: int, inicio: str = "2024-01-01") -> pd.DataFrame:
    """Datas e covariáveis de calendário (índice t começa em 0)."""
    datas = pd.date_range(inicio, periods=n_dias, freq="D")
    return pd.DataFrame(
        {
            "data": datas,
            "t": np.arange(n_dias),
            "dia_semana": datas.day_of_week,
            "fim_de_mes": datas.is_month_end.astype(int),
        }
    )


def componente_deterministico(params: ParametrosMetrica, cal: pd.DataFrame) -> np.ndarray:
    """Média do processo em cada dia (vetor de tamanho n_dias)."""
    efeito = np.asarray(params.efeito_dia_semana)[cal["dia_semana"].to_numpy()]
    return (
        params.nivel
        + params.tendencia * cal["t"].to_numpy()
        + efeito
        + params.efeito_fim_de_mes * cal["fim_de_mes"].to_numpy()
    )


def ruido_ar1(
    phi: float, sigma_x: float, n_rep: int, n_dias: int, rng: np.random.Generator
) -> np.ndarray:
    """Matriz (n_rep, n_dias) de trajetórias AR(1) estacionárias."""
    sigma_a = sigma_x * np.sqrt(1.0 - phi**2)
    choques = rng.standard_normal((n_rep, n_dias)) * sigma_a
    # primeiro valor da distribuição estacionária: evita período de aquecimento
    choques[:, 0] = rng.standard_normal(n_rep) * sigma_x
    return lfilter([1.0], [1.0, -phi], choques, axis=1)


@dataclass
class SeriesSimuladas:
    calendario: pd.DataFrame  # calendário sem deslocamento (data inicial comum)
    media: np.ndarray  # (n_dias,) ou (n_rep, n_dias) se houver deslocamentos
    ruido: np.ndarray  # (n_rep, n_dias)
    params: ParametrosMetrica
    deslocamentos: np.ndarray | None = None  # dias somados à data inicial, por réplica
    calendario_longo: pd.DataFrame | None = None

    @property
    def y(self) -> np.ndarray:
        return self.media + self.ruido

    def calendario_deslocado(self, d: int) -> pd.DataFrame:
        """Calendário de uma réplica cuja série começa `d` dias depois da data inicial."""
        if self.calendario_longo is None:
            return self.calendario
        n = self.ruido.shape[1]
        cal = self.calendario_longo.iloc[d : d + n].reset_index(drop=True).copy()
        cal["t"] = np.arange(n)
        return cal

    def grupos_calendario(self) -> list[tuple[np.ndarray, pd.DataFrame]]:
        """Réplicas agrupadas por calendário: [(índices, calendário), ...]."""
        if self.deslocamentos is None:
            return [(np.arange(self.ruido.shape[0]), self.calendario)]
        return [
            (np.flatnonzero(self.deslocamentos == d), self.calendario_deslocado(int(d)))
            for d in np.unique(self.deslocamentos)
        ]


def simular(
    params: ParametrosMetrica,
    n_dias: int,
    n_rep: int,
    rng: np.random.Generator,
    inicio: str = "2024-01-01",
    deslocamentos: np.ndarray | None = None,
) -> SeriesSimuladas:
    """Simula `n_rep` trajetórias de `n_dias` dias. Com `deslocamentos` (um por
    réplica), a réplica r começa `deslocamentos[r]` dias depois de `inicio`."""
    cal = calendario(n_dias, inicio)
    ruido = ruido_ar1(params.phi, params.sigma_x, n_rep, n_dias, rng)
    if deslocamentos is None:
        return SeriesSimuladas(cal, componente_deterministico(params, cal), ruido, params)
    deslocamentos = np.asarray(deslocamentos, dtype=int)
    longo = calendario(n_dias + int(deslocamentos.max()), inicio)
    sim = SeriesSimuladas(cal, np.empty((n_rep, n_dias)), ruido, params, deslocamentos, longo)
    for idx, cal_d in sim.grupos_calendario():
        sim.media[idx] = componente_deterministico(params, cal_d)
    return sim
