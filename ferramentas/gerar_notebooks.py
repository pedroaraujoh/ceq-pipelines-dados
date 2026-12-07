"""Gera os notebooks do projeto (código das células abaixo)."""
import sys
from pathlib import Path

import nbformat as nbf

DEST = Path(sys.argv[1])


def nb(celulas):
    n = nbf.v4.new_notebook()
    n.metadata["kernelspec"] = {"name": "python3", "display_name": "Python 3", "language": "python"}
    for tipo, src in celulas:
        src = src.strip("\n")
        n.cells.append(nbf.v4.new_markdown_cell(src) if tipo == "md" else nbf.v4.new_code_cell(src))
    return n


SETUP = """
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from ceq import figuras as fg
fg.estilo()
RAIZ = Path.cwd().parent
FIG = RAIZ / "resultados" / "figuras"
TAB = RAIZ / "resultados" / "tabelas"
"""

# ---------------------------------------------------------------- 01
nb01 = nb([
    ("md", """
# 01 · Modelo de simulação e falhas

Apresenta o processo gerador das métricas diárias de um pipeline e os quatro tipos de falha injetados. Gera as figuras do capítulo de metodologia.
"""),
    ("code", SETUP + """
from ceq.simulacao import ParametrosMetrica, simular
from ceq.falhas import injetar_falha
"""),
    ("md", r"""
## Processo sob controle

Métrica: $y_t = \log(\text{volume de linhas carregadas no dia } t)$.

$$y_t = \mu + \beta t + s_{d(t)} + f\,\mathbb{1}\{\text{fim de mês}\} + x_t, \qquad x_t = \phi x_{t-1} + a_t, \quad a_t \sim N(0, \sigma_a^2)$$

com $\sigma_a = \sigma_x\sqrt{1-\phi^2}$, de modo que $\operatorname{Var}(x_t) = \sigma_x^2$ para qualquer $\phi$. Isso isola o efeito da autocorrelação: a variabilidade marginal é a mesma em todos os cenários.
"""),
    ("code", """
params = ParametrosMetrica(phi=0.5)
params
"""),
    ("code", """
n1, n2 = 365, 365
sim = simular(params, n1 + n2, 1, np.random.default_rng(7))
datas = sim.calendario["data"]

fig, eixos = plt.subplots(2, 1, figsize=(8, 5))
fg.fig_serie(datas, sim.y[0], n1, "Série simulada: log do volume diário (φ = 0,5, com tendência)", ax=eixos[0])
janela = slice(0, 56)
eixos[1].plot(datas[janela], np.exp(sim.y[0, janela]) / 1e6, color=fg.SERIE, marker="o", ms=3)
eixos[1].set_title("Primeiras 8 semanas, em milhões de linhas: queda de volume no fim de semana", loc="left")
eixos[1].set_ylabel("volume (milhões)")
fig.tight_layout()
fg.salvar(fig, FIG / "01_serie_simulada.png")
"""),
    ("md", """
## Estrutura temporal: decomposição STL e autocorrelação

A decomposição STL (Cleveland et al., 1990) e a função de autocorrelação (FAC) mostram o que viola a suposição de independência dos gráficos clássicos.
"""),
    ("code", """
from statsmodels.tsa.seasonal import STL
from statsmodels.graphics.tsaplots import plot_acf

serie = pd.Series(sim.y[0, :n1], index=datas[:n1])
stl = STL(serie, period=7, robust=True).fit()

fig, eixos = plt.subplots(4, 1, figsize=(8, 6), sharex=True)
for ax, (nome, comp) in zip(eixos, [("observado", stl.observed), ("tendência", stl.trend), ("sazonal (7 dias)", stl.seasonal), ("resíduo", stl.resid)]):
    ax.plot(comp.index, comp.values, color=fg.SERIE, lw=0.8)
    ax.set_ylabel(nome)
eixos[0].set_title("Decomposição STL da Fase I", loc="left")
fig.tight_layout()
fg.salvar(fig, FIG / "01_stl.png")

fig, eixos = plt.subplots(1, 2, figsize=(8, 2.6))
plot_acf(serie.values, lags=28, ax=eixos[0], title="", color=fg.SERIE, vlines_kwargs={"colors": fg.SERIE})
eixos[0].set_title("FAC da série observada", loc="left")
plot_acf(stl.resid.values, lags=28, ax=eixos[1], title="", color=fg.SERIE, vlines_kwargs={"colors": fg.SERIE})
eixos[1].set_title("FAC do resíduo STL", loc="left")
fig.tight_layout()
fg.salvar(fig, FIG / "01_fac.png")
"""),
    ("md", """
A FAC da série observada tem picos nos lags 7, 14, 21 e 28 (sazonalidade semanal) e decai devagar (tendência). O resíduo STL ainda guarda a autocorrelação de curto prazo do AR(1). Um gráfico de controle aplicado sobre a série bruta trata essa estrutura previsível como se fosse sinal.

## Falhas injetadas

Todas começam no primeiro dia da Fase II. As magnitudes são medidas em unidades de $\\sigma_x$ (com $\\sigma_x = 0{,}08$, 1σ ≈ 8% do volume).
"""),
    ("code", """
falhas = [("degrau", 2.0, "Degrau de −2σ (carga parcial, ~15% a menos)"),
          ("deriva", 0.05, "Deriva de −0,05σ/dia (perda gradual)"),
          ("variancia", 2.0, "Variância ×2 (instabilidade na origem)"),
          ("congelamento", 0.0, "Congelamento (mesmo snapshot reentregue)")]
sim2 = simular(params, n1 + 120, 1, np.random.default_rng(11))
d = sim2.calendario["data"]
fig, eixos = plt.subplots(2, 2, figsize=(8, 4.6), sharey=True)
for ax, (tipo, mag, titulo) in zip(eixos.flat, falhas):
    y = injetar_falha(sim2.media, sim2.ruido.copy(), n1, tipo, mag, params.sigma_x)[0]
    ax.plot(d[n1 - 60:], sim2.y[0, n1 - 60:], color=fg.TEXTO_2, lw=0.8, label="sem falha")
    ax.plot(d[n1:], y[n1:], color=fg.FALHA, lw=0.9, label="com falha")
    ax.axvline(d[n1], color=fg.TEXTO_2, ls="--", lw=0.7)
    ax.set_title(titulo, loc="left", fontsize=9)
    ax.tick_params(axis="x", labelrotation=30, labelsize=7)
eixos[0, 0].legend(fontsize=8)
fig.tight_layout()
fg.salvar(fig, FIG / "01_falhas.png")
"""),
    ("md", """
## Parâmetros e realismo

| parâmetro | valor | justificativa |
|---|---|---|
| nível | log(10⁶) | tabela com ~1 milhão de linhas por dia |
| tendência | 0 ou 0,0005/dia | ausente ou ~20% de crescimento ao ano |
| efeito de dia da semana | sábado −0,35, domingo −0,45 | volume de ~30-36% menor no fim de semana |
| efeito de fim de mês | +0,15 | fechamento mensal (~16% a mais) |
| σ_x | 0,08 | variação diária típica de ~8% |
| φ | 0; 0,25; 0,5; 0,75 | de ausência a forte persistência |

Os valores foram escolhidos por plausibilidade para uma tabela transacional típica, não estimados de uma base específica. Para outros cenários, ajuste `ParametrosMetrica`.
"""),
])

# ---------------------------------------------------------------- 02
nb02 = nb([
    ("md", """
# 02 · Gráficos de controle: exemplo em uma série

Uma única série (φ = 0,5, sem tendência) com um degrau de −2σ a partir do dia 90 da Fase II. Compara a carta de Shewhart aplicada diretamente com as cartas aplicadas ao resíduo do modelo. Os limites são os de livro-texto (ARL₀ = 370 sob dados i.i.d.).
"""),
    ("code", SETUP + """
from ceq.simulacao import ParametrosMetrica, simular
from ceq.falhas import injetar_falha
from ceq.abordagens import padronizar
from ceq.cartas import estatistica_shewhart, estatistica_ewma, estatistica_cusum
from ceq.experimento import ConfigExperimento, limiares_livro

cfg = ConfigExperimento()
lim = limiares_livro(cfg)
lim
"""),
    ("code", """
params = ParametrosMetrica(phi=0.5, tendencia=0.0)
n1, n2, inicio = 365, 180, 90
sim = simular(params, n1 + n2, 1, np.random.default_rng(2026))
y = injetar_falha(sim.media, sim.ruido.copy(), n1 + inicio, "degrau", 2.0, params.sigma_x)

z_dir = padronizar(y, sim.calendario, n1, "direta")
z_des = padronizar(y, sim.calendario, n1, "dessazonalizada")
z_mod = padronizar(y, sim.calendario, n1, "modelo")

paineis = [
    (estatistica_shewhart(z_dir)[0], lim["shewhart"], "Shewhart, série direta: limites largos, detecção intermitente"),
    (estatistica_shewhart(z_des)[0], lim["shewhart"], "Shewhart, série dessazonalizada"),
    (estatistica_shewhart(z_mod)[0], lim["shewhart"], "Shewhart, resíduo do modelo"),
    (estatistica_ewma(z_mod, cfg.lam)[0], lim["ewma"], "EWMA (λ = 0,2), resíduo do modelo"),
    (estatistica_cusum(z_mod, cfg.k)[0], lim["cusum"], "CUSUM (k = 0,5), resíduo do modelo"),
]
fig, eixos = plt.subplots(len(paineis), 1, figsize=(8, 10), sharex=True)
for ax, (s, h, titulo) in zip(eixos, paineis):
    fg.fig_carta(s, h, titulo, inicio_falha=inicio + 1, ax=ax)
for ax in eixos[:-1]:
    ax.set_xlabel("")
fig.tight_layout()
fg.salvar(fig, FIG / "02_cartas_exemplo.png")
"""),
    ("code", """
def primeiro_alarme(s, h, a_partir=0):
    idx = np.flatnonzero(s[a_partir:] > h)
    return int(idx[0]) + 1 if idx.size else None

resumo = pd.DataFrame([
    {"painel": titulo.split(":")[0],
     "alarmes falsos (dias 1-90)": int((s[:inicio] > h).sum()),
     "dias até detectar a falha": primeiro_alarme(s, h, inicio)}
    for s, h, titulo in paineis
])
resumo
"""),
    ("md", """
Na série direta, a amplitude móvel inclui os saltos de sexta para sábado e de domingo para segunda. Isso infla σ̂ e alarga os limites: a carta quase não dá alarme falso, mas também detecta a falha só de forma intermitente, nos dias em que a queda se soma ao vale do fim de semana. Na série dessazonalizada o problema se inverte. A autocorrelação faz a amplitude móvel subestimar σ_x, os limites ficam estreitos demais e aparecem alarmes falsos antes da falha. No resíduo do modelo, os pontos sob controle se comportam como ruído branco, e as três cartas detectam o degrau.

Observe também, no Shewhart do resíduo, o **efeito de recuperação da previsão**. O resíduo salta no primeiro dia da falha e depois volta a um patamar menor, $(1-\\phi)\\delta$, porque o modelo AR "absorve" parte do degrau a partir do dia seguinte. É por isso que, com φ alto, EWMA e CUSUM ganham vantagem: acumulam esse desvio pequeno e persistente.
"""),
])

# ---------------------------------------------------------------- 03
nb03 = nb([
    ("md", """
# 03 · Experimentos de Monte Carlo

- **A:** ARL₀ com limites de livro-texto em cada cenário.
- **B:** limites calibrados para ARL₀ = 370 por cenário e método, validação do ARL₀ em amostra independente e desempenho sob falha (início no 1º dia da Fase II).
- **C:** estado estacionário (falha após 60 dias sob controle).
- **D:** congelamento por dia da semana.

Os resultados vão para `resultados/*.csv`. A semente é fixa, então a execução é reprodutível.
"""),
    ("code", SETUP + """
import json, time
from dataclasses import asdict
from ceq.experimento import ConfigExperimento, limiares_livro, experimento_a, experimento_b

cfg = ConfigExperimento(n_rep=5000)
(RAIZ / "resultados" / "config.json").write_text(json.dumps(asdict(cfg), indent=2, default=str))
cfg
"""),
    ("code", """
t0 = time.time()
lim = limiares_livro(cfg)
print("limites de livro-texto:", {k: round(v, 3) for k, v in lim.items()})
res_a = experimento_a(cfg, lim)
res_a.to_csv(RAIZ / "resultados" / "experimento_a_arl0_livro.csv", index=False)
print(f"A: {len(res_a)} linhas em {time.time() - t0:.0f}s")
"""),
    ("code", """
t0 = time.time()
calib, desemp = experimento_b(cfg)
calib.to_csv(RAIZ / "resultados" / "experimento_b_calibracao.csv", index=False)
desemp.to_csv(RAIZ / "resultados" / "experimento_b_desempenho.csv", index=False)
print(f"B: {len(calib)} + {len(desemp)} linhas em {time.time() - t0:.0f}s")
"""),
    ("code", """
# Erro de Monte Carlo: o maior erro padrão relativo do ARL₀ validado
(calib["ep_arl"] / calib["arl"]).describe()
"""),
    ("md", """
## Experimento C: estado estacionário

Falha iniciada após 60 dias sob controle; mesmos limites calibrados do experimento B.
"""),
    ("code", """
from ceq.experimento import experimento_estacionario, experimento_congelamento_por_dia
t0 = time.time()
est = experimento_estacionario(cfg, tau=60)
est.to_csv(RAIZ / "resultados" / "experimento_c_estacionario.csv", index=False)
print(f"C: {len(est)} linhas em {time.time() - t0:.0f}s")
"""),
    ("md", """
## Experimento D: congelamento por dia da semana

Congelamento iniciado em cada dia da semana (φ = 0,5, sem tendência).
"""),
    ("code", """
t0 = time.time()
cong = experimento_congelamento_por_dia(cfg, phi=0.5)
cong.to_csv(RAIZ / "resultados" / "experimento_d_congelamento_dia.csv", index=False)
print(f"D: {len(cong)} linhas em {time.time() - t0:.0f}s")
dias = ["segunda", "terça", "quarta", "quinta", "sexta", "sábado", "domingo"]
cong.pivot_table(index=["carta", "abordagem"], columns="dia_congelado", values="p_ate_7")[dias].round(2)
"""),
])

# ---------------------------------------------------------------- 04
nb04 = nb([
    ("md", """
# 04 · Resultados: tabelas e figuras

Lê os CSV do notebook 03 e gera as tabelas (`resultados/tabelas/*.md`) e figuras (`resultados/figuras/*.png`) do capítulo de resultados.
"""),
    ("code", SETUP + """
a = pd.read_csv(RAIZ / "resultados" / "experimento_a_arl0_livro.csv")
cal = pd.read_csv(RAIZ / "resultados" / "experimento_b_calibracao.csv")
des = pd.read_csv(RAIZ / "resultados" / "experimento_b_desempenho.csv")
TAB.mkdir(parents=True, exist_ok=True)

ORDEM = [(c, ab) for ab in ["direta", "dessazonalizada", "modelo"] for c in ["shewhart", "ewma", "cusum"]] + [("regra", "semanal")]
def nome_metodo(c, ab):
    return "Regra semanal (±20%)" if c == "regra" else f"{fg.NOME_CARTA[c]} · {fg.ROTULO[ab]}"
for df in (a, cal, des):
    df["metodo"] = [nome_metodo(c, ab) for c, ab in zip(df["carta"], df["abordagem"])]
ORDEM_NOMES = [nome_metodo(c, ab) for c, ab in ORDEM]

def salvar_tabela(df, nome, casas=1):
    (TAB / f"{nome}.md").write_text(df.round(casas).to_markdown())
    return df.round(casas)
"""),
    ("md", "## Experimento A: ARL₀ com limites de livro-texto"),
    ("code", """
def rotulo_cenario(r):
    if r["cenario"] == "referencia_iid":
        return "i.i.d."
    return f"{'com' if r['tendencia'] > 0 else 'sem'} tend.\\nφ={r['phi']}"
a["col"] = a.apply(rotulo_cenario, axis=1)
cols = ["i.i.d."] + [c for c in a["col"].drop_duplicates() if c != "i.i.d."]
tab_a = a.pivot_table(index="metodo", columns="col", values="arl").loc[ORDEM_NOMES, cols]
fig, ax = fg.fig_heatmap_arl0(tab_a, titulo="ARL₀ com limites de livro-texto (nominal = 370; azul = mais alarmes falsos)")
fg.salvar(fig, FIG / "04_heatmap_arl0_livro.png")
salvar_tabela(tab_a.rename(columns=lambda c: c.replace("\\n", " ")), "tab_a_arl0_livro")
"""),
    ("md", "## Experimento B: limites calibrados (ARL₀ = 370)"),
    ("code", """
lim_tab = cal.pivot_table(index="metodo", columns=["tendencia", "phi"], values="limiar").loc[ORDEM_NOMES]
salvar_tabela(lim_tab, "tab_b_limiares_calibrados", 2)
"""),
    ("code", """
val_tab = cal.pivot_table(index="metodo", columns=["tendencia", "phi"], values="arl").loc[ORDEM_NOMES]
salvar_tabela(val_tab, "tab_b_arl0_validacao")
"""),
    ("md", "### Desempenho sob falha (cenário sem tendência)"),
    ("code", """
sem_tend = des[des["tendencia"] == 0]
rotulos = {"degrau": "magnitude do degrau (σ)", "deriva": "taxa da deriva (σ/dia)", "variancia": "fator sobre σ"}
for falha, rx in rotulos.items():
    fig, _ = fg.fig_curvas_arl1(sem_tend, falha, rotulo_x=rx)
    fg.salvar(fig, FIG / f"04_arl1_{falha}.png")
    plt.show()
"""),
    ("code", """
for falha in ["degrau", "deriva", "variancia", "congelamento"]:
    for metrica, nome in [("arl", "arl1"), ("p_ate_7", "p7")]:
        t = sem_tend[sem_tend["falha"] == falha].pivot_table(index="metodo", columns=["magnitude", "phi"], values=metrica).loc[ORDEM_NOMES]
        salvar_tabela(t, f"tab_b_{nome}_{falha}", 1 if metrica == "arl" else 2)
sem_tend[sem_tend["falha"] == "congelamento"].pivot_table(index="metodo", columns="phi", values=["arl", "p_ate_7"]).loc[ORDEM_NOMES].round(2)
"""),
    ("md", "### Efeito da tendência não modelada (degrau de 2σ)"),
    ("code", """
t = des[(des["falha"] == "degrau") & (des["magnitude"] == 2.0)].pivot_table(index="metodo", columns=["tendencia", "phi"], values="arl").loc[ORDEM_NOMES]
salvar_tabela(t, "tab_b_tendencia_degrau2")
"""),
    ("md", "## Números-chave para o texto"),
    ("code", """
def arl_de(df, **f):
    m = np.ones(len(df), bool)
    for k, v in f.items():
        m &= df[k] == v
    return float(df.loc[m, "arl"].iloc[0])

chave = {
    "ARL0 Shewhart direta, sem tendência, φ=0,5": arl_de(a, carta="shewhart", abordagem="direta", tendencia=0.0, phi=0.5, cenario="tend=0.0|phi=0.5"),
    "ARL0 Shewhart modelo, sem tendência, φ=0,5": arl_de(a, carta="shewhart", abordagem="modelo", tendencia=0.0, phi=0.5, cenario="tend=0.0|phi=0.5"),
    "ARL0 regra semanal 20%, sem tendência, φ=0,5": arl_de(a, carta="regra", abordagem="semanal", tendencia=0.0, phi=0.5, cenario="tend=0.0|phi=0.5"),
    "Limiar calibrado regra semanal, sem tendência, φ=0,5": float(cal.query("carta=='regra' and tendencia==0 and phi==0.5")["limiar"].iloc[0]),
}
{k: round(v, 2) for k, v in chave.items()}
"""),
])

DEST.mkdir(parents=True, exist_ok=True)
for nome, n in [("01_simulacao_e_falhas", nb01), ("02_cartas_exemplo", nb02), ("03_experimentos", nb03), ("04_resultados", nb04)]:
    nbf.write(n, DEST / f"{nome}.ipynb")
print("ok")
