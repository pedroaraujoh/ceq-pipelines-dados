# Gráficos de controle para métricas de qualidade de pipelines de dados

Código, resultados e texto do artigo **"Gráficos de controle para métricas de qualidade de pipelines de dados: um estudo de simulação com tendência, sazonalidade e autocorrelação"**.

O estudo compara, por simulação de Monte Carlo, gráficos de Shewhart e CUSUM aplicados a uma métrica diária de pipeline de dados (log do volume de linhas carregadas). Os gráficos são aplicados de duas formas:
- à série original;
- aos resíduos de previsão de uma regressão com erro AR(1).

Uma regra de variação semanal de ±20% entra como referência. **Todos os dados são simulados.**

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `src/ceq/` | simulação, falhas, abordagens, gráficos de controle, experimentos e figuras |
| `tests/` | testes de validação (`pytest`) |
| `notebooks/` | 01 simulação e falhas · 02 gráficos de exemplo · 03 experimentos · 04 resultados |
| `resultados/` | CSVs dos experimentos, tabelas (`.md`) e figuras (`.png`) |
| `artigo/` | texto do artigo (`artigo.typ`, Typst) e `gerar.py`, que monta tabelas, figuras e o PDF |
| `ferramentas/gerar_notebooks.py` | regenera os notebooks a partir do código das células |

## Como reproduzir

```bash
uv venv .venv --python 3.11
uv pip install --python .venv/bin/python -r requirements.txt -e .
.venv/bin/python -m pytest -q
cd notebooks
for n in 01_simulacao_e_falhas 02_cartas_exemplo 03_experimentos 04_resultados; do
  ../.venv/bin/jupyter nbconvert --to notebook --execute --inplace $n.ipynb
done
cd .. && .venv/bin/python artigo/gerar.py   # gera artigo/artigo.pdf
```

A semente é fixa (20261206): a execução reproduz exatamente os CSVs de `resultados/`. O notebook 03 roda os experimentos completos (5.000 réplicas por cenário) em poucos minutos.

## Experimentos

| | Descrição |
|---|---|
| A | ARL₀ com limites de livro-texto em cenários com e sem tendência e φ ∈ {0; 0,25; 0,5; 0,75} |
| Checagem do A | ARL₀ dos resíduos nos cenários sem tendência, com e sem o termo de tendência no modelo (mesmas réplicas) |
| B | limites ajustados para ARL₀ = 370 e desempenho sob degrau, deriva, aumento de variância e congelamento |

Nos dois experimentos a data inicial de cada réplica é sorteada ao longo de um ano, para que o dia da semana e a posição no mês em que a Fase II (e a falha) começa variem entre réplicas.
