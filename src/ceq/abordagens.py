"""Três formas de transformar a métrica em estatística padronizada (Fase II).

Todas estimam os parâmetros apenas com a Fase I (histórico sob controle) e
devolvem z_t para cada dia da Fase II. Sob controle e com o modelo correto,
z_t deve se comportar como N(0, 1) i.i.d.

- direta: z = (y - média da Fase I) / σ̂, com σ̂ = MR̄ / d2 (carta de
  medidas individuais "de livro").
- dessazonalizada: subtrai a média de cada dia da semana na Fase I; σ̂ pela
  amplitude móvel da série dessazonalizada. É a prática comum de "comparar com
  o mesmo dia da semana".
- modelo: regressão (intercepto, tendência, dia da semana, fim de mês) com erro
  AR(1); z é o erro de previsão um passo à frente padronizado (Alwan e
  Roberts, 1988; Montgomery e Mastrangelo, 1991).
"""
from __future__ import annotations

import numpy as np
import pandas as pd

D2 = 1.128  # constante d2 para amplitude móvel de 2 observações
ABORDAGENS = ("direta", "dessazonalizada", "modelo")


def sigma_amplitude_movel(x: np.ndarray) -> np.ndarray:
    """σ̂ = MR̄ / d2, linha a linha."""
    return np.abs(np.diff(x, axis=1)).mean(axis=1) / D2


def matriz_planejamento(cal: pd.DataFrame, escala_t: float = 365.0) -> np.ndarray:
    """Intercepto, t (em anos), 6 indicadoras de dia da semana e fim de mês."""
    dia = cal["dia_semana"].to_numpy()
    colunas = [np.ones(len(cal)), cal["t"].to_numpy() / escala_t]
    colunas += [(dia == d).astype(float) for d in range(1, 7)]
    colunas.append(cal["fim_de_mes"].to_numpy().astype(float))
    return np.column_stack(colunas)


def padronizar_direta(y: np.ndarray, n1: int) -> np.ndarray:
    y1, y2 = y[:, :n1], y[:, n1:]
    centro = y1.mean(axis=1, keepdims=True)
    sigma = sigma_amplitude_movel(y1)[:, None]
    return (y2 - centro) / sigma


def padronizar_dessazonalizada(y: np.ndarray, dia_semana: np.ndarray, n1: int) -> np.ndarray:
    y1 = y[:, :n1]
    dia1 = dia_semana[:n1]
    medias = np.column_stack([y1[:, dia1 == d].mean(axis=1) for d in range(7)])  # (R, 7)
    d = y - medias[:, dia_semana]
    sigma = sigma_amplitude_movel(d[:, :n1])[:, None]
    return d[:, n1:] / sigma


def ajustar_modelo(y1: np.ndarray, x1: np.ndarray) -> dict[str, np.ndarray]:
    """Mínimos quadrados para a média e AR(1) nos resíduos, por réplica."""
    beta, *_ = np.linalg.lstsq(x1, y1.T, rcond=None)  # (p, R)
    r1 = y1 - (x1 @ beta).T
    phi = (r1[:, 1:] * r1[:, :-1]).sum(axis=1) / (r1[:, :-1] ** 2).sum(axis=1)
    a1 = r1[:, 1:] - phi[:, None] * r1[:, :-1]
    gl = a1.shape[1] - x1.shape[1] - 1
    sigma_a = np.sqrt((a1**2).sum(axis=1) / gl)
    return {"beta": beta, "phi": phi, "sigma_a": sigma_a, "ultimo_residuo": r1[:, -1]}


def padronizar_modelo(y: np.ndarray, x: np.ndarray, n1: int) -> np.ndarray:
    ajuste = ajustar_modelo(y[:, :n1], x[:n1])
    r2 = y[:, n1:] - (x[n1:] @ ajuste["beta"]).T
    anterior = np.column_stack([ajuste["ultimo_residuo"], r2[:, :-1]])
    a2 = r2 - ajuste["phi"][:, None] * anterior
    return a2 / ajuste["sigma_a"][:, None]


def padronizar(y: np.ndarray, cal: pd.DataFrame, n1: int, abordagem: str) -> np.ndarray:
    if abordagem == "direta":
        return padronizar_direta(y, n1)
    if abordagem == "dessazonalizada":
        return padronizar_dessazonalizada(y, cal["dia_semana"].to_numpy(), n1)
    if abordagem == "modelo":
        return padronizar_modelo(y, matriz_planejamento(cal), n1)
    raise ValueError(f"abordagem desconhecida: {abordagem}")
