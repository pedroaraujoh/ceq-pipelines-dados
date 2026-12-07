"""Gera tabelas e figuras do artigo a partir dos CSVs e compila o PDF (Typst).

Uso (na raiz do projeto):  .venv/bin/python artigo/gerar.py

Se existir artigo/declaracao.pdf, ele é anexado como última página de artigo/artigo.pdf.
"""
from __future__ import annotations

import shutil
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import pandas as pd
import typst
from pypdf import PdfWriter

from ceq import figuras as fg

RAIZ = Path(__file__).resolve().parent.parent
ART = RAIZ / "artigo"
RES = RAIZ / "resultados"
FIG_ART = ART / "figuras"

ORDEM = [(c, ab) for ab in ["direta", "dessazonalizada", "modelo"] for c in ["shewhart", "ewma", "cusum"]] + [("regra", "semanal")]
NOME_AB = {"direta": "direta", "dessazonalizada": "dessazonalizada", "modelo": "resíduo do modelo"}
DIAS = ["segunda", "terça", "quarta", "quinta", "sexta", "sábado", "domingo"]


def nome(c: str, ab: str) -> str:
    return "Regra semanal" if c == "regra" else f"{fg.NOME_CARTA[c]} ({NOME_AB[ab]})"


def num(v: float, casas: int = 1, censura: float = 0.0) -> str:
    """Número no padrão brasileiro; * quando > 1% das réplicas foram censuradas."""
    if pd.isna(v):
        return "..."
    s = f"{v:,.{casas}f}".replace(",", "X").replace(".", ",").replace("X", ".")
    return s + ("\\*" if censura > 0.01 else "")


def tabela_typst(nome_var: str, cabecalho: list[list[tuple[str, int]]], linhas: list[list[str]], larg_primeira="auto") -> str:
    """Tabela em estilo IBGE: traço superior, traço sob o cabeçalho e traço inferior, sem verticais."""
    ncol = len(linhas[0])
    partes = [f"#let {nome_var} = table(\n  columns: ({larg_primeira}, " + ", ".join(["1fr"] * (ncol - 1)) + "),",
              "  align: (left, " + ", ".join(["center"] * (ncol - 1)) + "),",
              "  stroke: none, inset: (x: 4pt, y: 3pt),",
              "  table.hline(stroke: 0.8pt),"]
    for i, linha_cab in enumerate(cabecalho):
        celulas = []
        for texto, span in linha_cab:
            celulas.append(f"table.cell(colspan: {span})[{texto}]" if span > 1 else f"[{texto}]")
        partes.append("  " + ", ".join(celulas) + ",")
        if i < len(cabecalho) - 1:
            # traço parcial sob os grupos do cabeçalho
            pos = 0
            for texto, span in linha_cab:
                if span > 1:
                    partes.append(f"  table.hline(start: {pos}, end: {pos + span}, stroke: 0.4pt),")
                pos += span
    partes.append("  table.hline(stroke: 0.6pt),")
    for linha in linhas:
        partes.append("  " + ", ".join(f"[{c}]" for c in linha) + ",")
    partes.append("  table.hline(stroke: 0.8pt),\n)")
    return "\n".join(partes)


def gerar_tabelas() -> str:
    cal = pd.read_csv(RES / "experimento_b_calibracao.csv")
    des = pd.read_csv(RES / "experimento_b_desempenho.csv")
    est = pd.read_csv(RES / "experimento_c_estacionario.csv")
    con = pd.read_csv(RES / "experimento_d_congelamento_dia.csv")
    a = pd.read_csv(RES / "experimento_a_arl0_livro.csv")
    saida = []

    # Tabela 3: limites calibrados
    livro = a[a["cenario"] == "referencia_iid"].set_index(["carta", "abordagem"])["limiar"]
    linhas = []
    for c, ab in ORDEM:
        q = cal[(cal["carta"] == c) & (cal["abordagem"] == ab)]
        v = [q[(q["tendencia"] == 0) & (q["phi"] == p)]["limiar"].iloc[0] for p in (0.0, 0.5, 0.75)]
        v.append(q[(q["tendencia"] > 0) & (q["phi"] == 0.5)]["limiar"].iloc[0])
        linhas.append([nome(c, ab), num(livro[(c, ab)], 2)] + [num(x, 2) for x in v])
    saida.append(tabela_typst(
        "tab_limites",
        [[("Método", 1), ("Livro-texto", 1), ("Sem tendência", 3), ("Com tendência", 1)],
         [("", 1), ("", 1), ("φ = 0", 1), ("φ = 0,5", 1), ("φ = 0,75", 1), ("φ = 0,5", 1)]],
        linhas, "4.6cm"))

    # Tabela 4: degrau, sem tendência
    s = des[des["tendencia"] == 0]
    linhas = []
    for c, ab in ORDEM:
        linha = [nome(c, ab)]
        for d in (1.0, 2.0, 3.0):
            for p in (0.0, 0.75):
                r = s[(s["carta"] == c) & (s["abordagem"] == ab) & (s["falha"] == "degrau") & (s["magnitude"] == d) & (s["phi"] == p)].iloc[0]
                linha.append(num(r["arl"], 1, r["p_censurado"]))
        linhas.append(linha)
    saida.append(tabela_typst(
        "tab_degrau",
        [[("Método", 1), ("δ = 1σ", 2), ("δ = 2σ", 2), ("δ = 3σ", 2)],
         [("", 1)] + [("φ = 0", 1), ("φ = 0,75", 1)] * 3],
        linhas, "4.6cm"))

    # Tabela 5: variância ×2 e deriva 0,05σ/dia, sem tendência
    linhas = []
    for c, ab in ORDEM:
        linha = [nome(c, ab)]
        for f, m in (("variancia", 2.0), ("deriva", 0.05)):
            for p in (0.0, 0.75):
                r = s[(s["carta"] == c) & (s["abordagem"] == ab) & (s["falha"] == f) & (s["magnitude"] == m) & (s["phi"] == p)].iloc[0]
                linha.append(num(r["arl"], 1, r["p_censurado"]))
        linhas.append(linha)
    saida.append(tabela_typst(
        "tab_var_deriva",
        [[("Método", 1), ("Variância × 2", 2), ("Deriva de 0,05σ/dia", 2)],
         [("", 1)] + [("φ = 0", 1), ("φ = 0,75", 1)] * 2],
        linhas, "4.6cm"))

    # Tabela 6: congelamento por dia da semana (P(RL ≤ 7)), φ = 0,5
    linhas = []
    for c, ab in ORDEM:
        q = con[(con["carta"] == c) & (con["abordagem"] == ab)].set_index("dia_congelado")
        linhas.append([nome(c, ab)] + [num(q.loc[d, "p_ate_7"], 2) for d in DIAS])
    saida.append(tabela_typst(
        "tab_congelamento",
        [[("Método", 1), ("Dia da semana do valor congelado", 7)],
         [("", 1)] + [(d[:3].capitalize() + ".", 1) for d in DIAS]],
        linhas, "4.6cm"))

    # Tabela 7: estado zero × estacionário
    e = est[est["tendencia"] == 0]
    linhas = []
    for c, ab in ORDEM:
        linha = [nome(c, ab)]
        for d, p in ((3.0, 0.0), (3.0, 0.75), (1.0, 0.75)):
            r0 = s[(s["carta"] == c) & (s["abordagem"] == ab) & (s["falha"] == "degrau") & (s["magnitude"] == d) & (s["phi"] == p)].iloc[0]
            r1 = e[(e["carta"] == c) & (e["abordagem"] == ab) & (e["falha"] == "degrau") & (e["magnitude"] == d) & (e["phi"] == p)].iloc[0]
            linha += [num(r0["arl"], 1, r0["p_censurado"]), num(r1["arl"], 1, r1["p_censurado"])]
        linhas.append(linha)
    saida.append(tabela_typst(
        "tab_estacionario",
        [[("Método", 1), ("δ = 3σ; φ = 0", 2), ("δ = 3σ; φ = 0,75", 2), ("δ = 1σ; φ = 0,75", 2)],
         [("", 1)] + [("Zero", 1), ("Estac.", 1)] * 3],
        linhas, "4.6cm"))
    return "\n\n".join(saida) + "\n"


def gerar_figuras() -> None:
    FIG_ART.mkdir(parents=True, exist_ok=True)
    for nome_arq in ["01_serie_simulada.png", "01_fac.png", "01_falhas.png", "02_cartas_exemplo.png", "04_arl1_degrau.png"]:
        shutil.copy(RES / "figuras" / nome_arq, FIG_ART / nome_arq)
    # mapa de calor sem título interno (o título vai acima, no padrão ABNT)
    fg.estilo()
    a = pd.read_csv(RES / "experimento_a_arl0_livro.csv")
    a["metodo"] = [nome(c, ab) for c, ab in zip(a["carta"], a["abordagem"])]

    def rot(r):
        if r["cenario"] == "referencia_iid":
            return "i.i.d."
        return f"{'com' if r['tendencia'] > 0 else 'sem'} tend.\nφ = {str(r['phi']).replace('.', ',')}"

    a["col"] = a.apply(rot, axis=1)
    cols = ["i.i.d."] + [c for c in a["col"].drop_duplicates() if c != "i.i.d."]
    tab = a.pivot_table(index="metodo", columns="col", values="arl").loc[[nome(c, ab) for c, ab in ORDEM], cols]
    fig, _ = fg.fig_heatmap_arl0(tab, titulo="")
    fg.salvar(fig, FIG_ART / "04_heatmap_arl0_livro.png")


def compilar() -> Path:
    (ART / "tabelas.typ").write_text(gerar_tabelas(), encoding="utf-8")
    gerar_figuras()
    destino = ART / "build" / "artigo.pdf"
    destino.parent.mkdir(exist_ok=True)
    typst.compile(str(ART / "artigo.typ"), output=str(destino), root=str(RAIZ))
    final = ART / "artigo.pdf"
    declaracao = ART / "declaracao.pdf"
    w = PdfWriter()
    w.append(str(destino))
    if declaracao.exists():
        w.append(str(declaracao))
    else:
        print("aviso: artigo/declaracao.pdf não encontrado; PDF gerado sem a declaração.")
    with open(final, "wb") as f:
        w.write(f)
    print(f"ok: {final} ({len(w.pages)} páginas)")
    return final


if __name__ == "__main__":
    compilar()
