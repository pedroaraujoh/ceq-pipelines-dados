"""Falhas típicas de pipelines de dados, injetadas a partir do dia `inicio`.

| tipo          | interpretação no pipeline                         | magnitude          |
|---------------|---------------------------------------------------|--------------------|
| degrau        | carga parcial (perda de partição, filtro errado)  | queda em σ_x       |
| deriva        | degradação gradual (origem perdendo registros)    | queda em σ_x / dia |
| variancia     | instabilidade na origem (cargas irregulares)      | fator sobre σ_x    |
| congelamento  | dados congelados (mesmo snapshot reentregue)      | sem magnitude      |
"""
from __future__ import annotations

import numpy as np

TIPOS_FALHA = ("degrau", "deriva", "variancia", "congelamento")


def injetar_falha(
    media: np.ndarray,
    ruido: np.ndarray,
    inicio: int,
    tipo: str | None,
    magnitude: float = 0.0,
    sigma_x: float = 1.0,
) -> np.ndarray:
    """Devolve y (n_rep, n_dias) com a falha aplicada de `inicio` em diante."""
    y = media + ruido
    if tipo is None or tipo == "nenhuma":
        return y
    n_dias = y.shape[1]
    if not 0 < inicio < n_dias:
        raise ValueError("inicio deve estar dentro da série e depois do primeiro dia")

    if tipo == "degrau":
        y[:, inicio:] -= magnitude * sigma_x
    elif tipo == "deriva":
        passos = np.arange(1, n_dias - inicio + 1)
        y[:, inicio:] -= magnitude * sigma_x * passos
    elif tipo == "variancia":
        y[:, inicio:] = media[..., inicio:] + magnitude * ruido[:, inicio:]
    elif tipo == "congelamento":
        y[:, inicio:] = y[:, [inicio - 1]]
    else:
        raise ValueError(f"tipo de falha desconhecido: {tipo}")
    return y
