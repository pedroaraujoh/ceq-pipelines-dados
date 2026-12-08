"""Figuras do artigo (matplotlib, PNG estático para impressão).

Cores: paleta categórica validada (slots 1-4) com estilo de linha como
codificação secundária, para leitura em preto e branco e por daltônicos.
"""
from __future__ import annotations

from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
import numpy as np
import pandas as pd
from matplotlib.colors import LinearSegmentedColormap, TwoSlopeNorm

TEXTO = "#191919"
TEXTO_2 = "#666666"
GRADE = "#e6e6e6"
COR = {"direta": "#257de0", "modelo": "#00b894", "semanal": "#f2a600"}
LINHA = {"direta": "--", "modelo": "-", "semanal": ":"}
MARCA = {"direta": "o", "modelo": "D", "semanal": "^"}
ROTULO = {
    "direta": "Direta",
    "modelo": "Resíduo do modelo",
    "semanal": "Regra semanal",
}
NOME_CARTA = {"shewhart": "Shewhart", "cusum": "CUSUM", "regra": "Regra semanal"}
# divergente azul ↔ cinza ↔ vermelho (referência: ARL₀ nominal)
DIVERGENTE = LinearSegmentedColormap.from_list(
    "azul_vermelho", ["#0e3d7e", "#519ced", "#efefef", "#f08b8b", "#a3161a"]
)
SERIE = "#257de0"
FALHA = "#ec4647"


def estilo() -> None:
    mpl.rcParams.update(
        {
            "figure.dpi": 110,
            "savefig.dpi": 200,
            "savefig.bbox": "tight",
            "font.size": 9,
            "axes.titlesize": 10,
            "axes.labelsize": 9,
            "axes.edgecolor": TEXTO_2,
            "axes.labelcolor": TEXTO,
            "axes.titlecolor": TEXTO,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.grid": True,
            "grid.color": GRADE,
            "grid.linewidth": 0.6,
            "xtick.color": TEXTO_2,
            "ytick.color": TEXTO_2,
            "legend.frameon": False,
            "lines.linewidth": 1.4,
        }
    )


def br(v: float, casas: int | None = None) -> str:
    """Número com vírgula decimal (padrão brasileiro)."""
    s = f"{v:.{casas}f}" if casas is not None else f"{v:g}"
    return s.replace(".", ",")


class FormatadorVirgula(mticker.ScalarFormatter):
    """ScalarFormatter com vírgula decimal."""

    def __call__(self, x, pos=None):
        return super().__call__(x, pos).replace(".", ",")


def virgula_decimal(fig) -> None:
    """Troca ponto por vírgula nos rótulos numéricos dos eixos."""
    for ax in fig.axes:
        for eixo in (ax.xaxis, ax.yaxis):
            if type(eixo.get_major_formatter()) is mticker.ScalarFormatter:
                eixo.set_major_formatter(FormatadorVirgula())


def salvar(fig, caminho: str | Path) -> None:
    caminho = Path(caminho)
    caminho.parent.mkdir(parents=True, exist_ok=True)
    virgula_decimal(fig)
    fig.savefig(caminho)


def fig_serie(datas, y, inicio_fase2=None, titulo="", rotulo_y="ln(volume)", ax=None):
    ax = ax or plt.subplots(figsize=(8, 2.6))[1]
    ax.plot(datas, y, color=SERIE, lw=0.9)
    if inicio_fase2 is not None:
        ax.axvline(datas[inicio_fase2], color=TEXTO_2, lw=0.8, ls="--")
        ax.text(datas[inicio_fase2], ax.get_ylim()[1], "  início da Fase II", va="top", fontsize=8, color=TEXTO_2)
    ax.set_title(titulo, loc="left")
    ax.set_ylabel(rotulo_y)
    return ax


def fig_carta(estatistica, limiar, titulo="", inicio_falha=None, ax=None, rotulo_y="estatística"):
    """Estatística S_t ≥ 0 com limite h; alarmes marcados."""
    ax = ax or plt.subplots(figsize=(8, 2.4))[1]
    t = np.arange(1, len(estatistica) + 1)
    ax.plot(t, estatistica, color=SERIE, lw=0.9)
    ax.axhline(limiar, color=TEXTO, lw=0.9, ls="--")
    ax.annotate(
        f"h = {br(limiar, 2)}", xy=(1.0, limiar), xycoords=("axes fraction", "data"), xytext=(4, 0),
        textcoords="offset points", va="center", ha="left", fontsize=8, color=TEXTO,
    )
    alarmes = estatistica > limiar
    ax.scatter(t[alarmes], estatistica[alarmes], s=14, color=FALHA, zorder=3, label="alarme")
    if inicio_falha is not None:
        ax.axvline(inicio_falha, color=FALHA, lw=0.8, ls=":")
    ax.set_title(titulo, loc="left")
    ax.set_ylabel(rotulo_y)
    ax.set_xlabel("dia da Fase II")
    return ax


def fig_heatmap_arl0(tabela: pd.DataFrame, alvo: float = 370.0, titulo: str = "", censura: pd.DataFrame | None = None):
    """tabela: linhas = métodos, colunas = cenários, valores = ARL₀.

    `censura` (mesmo formato): proporção de réplicas censuradas; acima de 1% o
    valor é um limite inferior e aparece com o sinal ">".
    """
    razao = np.log2(tabela.to_numpy(dtype=float) / alvo)
    lim = max(4.0, np.nanmax(np.abs(razao)))
    fig, ax = plt.subplots(figsize=(1.0 + 0.85 * tabela.shape[1], 0.9 + 0.38 * tabela.shape[0]))
    ax.imshow(razao, cmap=DIVERGENTE, norm=TwoSlopeNorm(0.0, -lim, lim), aspect="auto")
    ax.grid(False)
    for (i, j), v in np.ndenumerate(tabela.to_numpy(dtype=float)):
        escuro = abs(razao[i, j]) > 0.6 * lim
        rotulo = f"{v:,.0f}".replace(",", ".")
        if censura is not None and censura.to_numpy(dtype=float)[i, j] > 0.01:
            rotulo = ">" + rotulo
        ax.text(j, i, rotulo, ha="center", va="center", fontsize=8, color="white" if escuro else TEXTO)
    ax.set_xticks(range(tabela.shape[1]), tabela.columns, rotation=0)
    ax.set_yticks(range(tabela.shape[0]), tabela.index)
    ax.tick_params(length=0)
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_title(titulo, loc="left")
    return fig, ax


def fig_curvas_arl1(df: pd.DataFrame, falha: str, metrica: str = "arl", phis=None, log=True, rotulo_x="magnitude"):
    """Pequenos múltiplos: linhas = φ, colunas = gráfico; uma linha por abordagem.

    A regra semanal (calibrada) aparece como referência em todos os painéis.
    """
    d = df[df["falha"] == falha]
    phis = phis if phis is not None else sorted(d["phi"].unique())
    cartas = ["shewhart", "cusum"]
    fig, eixos = plt.subplots(len(phis), len(cartas), figsize=(7, 1.9 * len(phis) + 0.6), sharex=True, sharey=True, squeeze=False)
    for i, phi in enumerate(phis):
        for j, carta in enumerate(cartas):
            ax = eixos[i, j]
            for abordagem, carta_m in [("direta", carta), ("modelo", carta), ("semanal", "regra")]:
                s = d[(d["phi"] == phi) & (d["carta"] == carta_m) & (d["abordagem"] == abordagem)].sort_values("magnitude")
                ax.plot(
                    s["magnitude"], s[metrica], color=COR[abordagem], ls=LINHA[abordagem],
                    marker=MARCA[abordagem], ms=4, label=ROTULO[abordagem],
                )
                # pontos censurados (> 1% sem alarme no horizonte): marcador vazado
                c = s[s["p_censurado"] > 0.01]
                ax.plot(c["magnitude"], c[metrica], ls="none", marker=MARCA[abordagem], ms=4,
                        mfc="white", mec=COR[abordagem], zorder=3)
            if log:
                ax.set_yscale("log")
            if i == 0:
                ax.set_title(NOME_CARTA[carta])
            if j == 0:
                ax.set_ylabel(f"$\\varphi$ = {br(phi)}\n{'ARL₁' if metrica == 'arl' else metrica}")
            if i == len(phis) - 1:
                ax.set_xlabel(rotulo_x)
    fig.tight_layout(rect=(0, 0, 1, 0.94))
    handles, labels = eixos[0, 0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="upper center", ncol=3, fontsize=8, frameon=False)
    return fig, eixos
