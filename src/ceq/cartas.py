"""Gráficos de controle bilaterais e comprimento de sequência (run length).

Cada gráfico é escrito como uma estatística S_t ≥ 0 que dispara alarme quando
S_t > h. Escrever assim separa a estatística (que não depende do limite) do
limite h, o que torna a calibração barata: o comprimento de sequência para um
limite h é o primeiro t em que o máximo acumulado de S passa de h.
"""
from __future__ import annotations

import numpy as np
from scipy.signal import lfilter

CARTAS = ("shewhart", "ewma", "cusum")


def estatistica_shewhart(z: np.ndarray) -> np.ndarray:
    return np.abs(z)


def estatistica_ewma(z: np.ndarray, lam: float = 0.2) -> np.ndarray:
    """|w_t| / σ_w(t), com w_0 = 0 e variância exata (não assintótica)."""
    w = lfilter([lam], [1.0, -(1.0 - lam)], z, axis=1)
    t = np.arange(1, z.shape[1] + 1)
    sd = np.sqrt(lam / (2.0 - lam) * (1.0 - (1.0 - lam) ** (2 * t)))
    return np.abs(w) / sd


def estatistica_cusum(z: np.ndarray, k: float = 0.5) -> np.ndarray:
    """CUSUM tabular bilateral: max(C+_t, C-_t)."""
    n_rep, n = z.shape
    cp = np.zeros(n_rep)
    cm = np.zeros(n_rep)
    s = np.empty_like(z, dtype=float)
    for t in range(n):
        cp = np.maximum(0.0, cp + z[:, t] - k)
        cm = np.maximum(0.0, cm - z[:, t] - k)
        s[:, t] = np.maximum(cp, cm)
    return s


def estatistica_regra_semanal(y: np.ndarray, n1: int) -> np.ndarray:
    """|variação relativa contra o mesmo dia da semana anterior| (y em log)."""
    return np.abs(np.expm1(y[:, n1:] - y[:, n1 - 7 : -7]))


def maximo_acumulado(s: np.ndarray) -> np.ndarray:
    return np.maximum.accumulate(s, axis=1)


def comprimento_sequencia(s_max: np.ndarray, limiar: float) -> tuple[np.ndarray, np.ndarray]:
    """Comprimento de sequência a partir do máximo acumulado.

    Retorna (rl, censurado). Sem alarme no horizonte, rl = horizonte e
    censurado = True (o ARL estimado vira um limite inferior).
    """
    n = s_max.shape[1]
    rl = (s_max <= limiar).sum(axis=1) + 1
    censurado = rl > n
    return np.minimum(rl, n), censurado


def arl(s_max: np.ndarray, limiar: float) -> float:
    rl, _ = comprimento_sequencia(s_max, limiar)
    return float(rl.mean())


def calibrar_limiar(s_max: np.ndarray, alvo: float = 370.0, tol: float = 1e-4, max_iter: int = 200) -> float:
    """Limiar h tal que ARL(h) ≈ alvo, por bissecção (ARL é não decrescente em h)."""
    lo, hi = 0.0, float(s_max.max())
    if arl(s_max, hi) < alvo:
        return float("nan")  # horizonte curto demais para atingir o alvo
    for _ in range(max_iter):
        meio = 0.5 * (lo + hi)
        if arl(s_max, meio) < alvo:
            lo = meio
        else:
            hi = meio
        if hi - lo < tol:
            break
    return hi


def resumo_rl(rl: np.ndarray, censurado: np.ndarray, janela: int = 7) -> dict[str, float]:
    n = len(rl)
    return {
        "arl": float(rl.mean()),
        "ep_arl": float(rl.std(ddof=1) / np.sqrt(n)),
        "sdrl": float(rl.std(ddof=1)),
        "mrl": float(np.median(rl)),
        f"p_ate_{janela}": float((rl <= janela).mean()),
        "p_censurado": float(censurado.mean()),
    }
