// Artigo: gráficos de controle para métricas de qualidade de pipelines de dados
// Formatação: ABNT (NBR 6022, 6023, 6024, 6028 e 10520:2023) e normas tabulares do IBGE
// Compilar com:  .venv/bin/python artigo/gerar.py

// ---------------------------------------------------------------- dados de identificação
#let ph(x) = highlight(fill: rgb("#fff3a0"))[#x]
#let autor = ph[NOME COMPLETO DO AUTOR]
#let instituicao = ph[NOME DA INSTITUIÇÃO]
#let email = ph[e-mail]
#let orientador = ph[Prof. NOME DO ORIENTADOR, titulação]
#let repositorio = link("https://github.com/pedroaraujoh/ceq-pipelines-dados")[https://github.com/pedroaraujoh/ceq-pipelines-dados]
#let ano = "2026"

// ---------------------------------------------------------------- formatação
#set document(title: "Gráficos de controle para métricas de qualidade de pipelines de dados")
#set page(
  paper: "a4",
  margin: (top: 3cm, left: 3cm, bottom: 2cm, right: 2cm),
  header-ascent: 0.8cm,
  header: context align(right, text(size: 10pt, counter(page).display())),
)
#set text(font: ("Times New Roman", "Liberation Serif"), size: 12pt, lang: "pt", region: "br",
  top-edge: "ascender", bottom-edge: "descender")
// espaçamento 1,5 (≈ 1,72 em entre linhas de base)
#set par(justify: true, leading: 0.62em, spacing: 0.62em, first-line-indent: (amount: 1.25cm, all: true))
#let simples(corpo) = { set par(leading: 0.08em, spacing: 0.5em); corpo }

#set heading(numbering: "1.1.1")
#show heading: it => {
  set par(first-line-indent: 0pt, justify: false, leading: 0.62em)
  set text(size: 12pt, weight: "regular")
  let n = if it.numbering != none { counter(heading).display(it.numbering) + h(0.6em) } else { none }
  block(above: 1.4em, below: 1.1em, sticky: true, {
    if it.numbering == none { align(center, text(weight: "bold", upper(it.body))) }
    else if it.level == 1 { text(weight: "bold")[#n#upper(it.body)] }
    else if it.level == 2 { [#n#upper(it.body)] }
    else if it.level == 3 { text(weight: "bold")[#n#it.body] }
    else { [#n#it.body] }
  })
}

#set enum(numbering: "a)", indent: 1.25cm, body-indent: 0.5em)
#show enum: set par(first-line-indent: 0pt)

#set math.equation(numbering: "(1)", supplement: [Equação])
#show math.equation.where(block: true): set align(start)
#show math.equation.where(block: true): set block(inset: (left: 1.25cm))
#show ref: it => {
  let el = it.element
  if el != none and el.func() == math.equation {
    link(el.location(), [Equação #numbering("(1)", ..counter(math.equation).at(el.location()))])
  } else { it }
}

#set figure.caption(position: top)
#set figure(gap: 0.4em)
#show figure: set block(breakable: false, above: 1.2em, below: 1.2em)
#show figure.caption: it => {
  set text(size: 10pt)
  set par(first-line-indent: 0pt, justify: false, leading: 0.08em)
  align(center)[#it.supplement #context it.counter.display(it.numbering) – #it.body]
}
#let fonte(t) = align(center, text(size: 10pt)[Fonte: #t])
#let fonte_padrao = [Elaboração própria (2026), com dados simulados.]
#let grafico(caminho, legenda, largura: 15cm, nota: none) = figure(
  kind: "grafico", supplement: [Gráfico], caption: legenda, placement: auto,
  box(width: largura, {
    image(caminho, width: 100%)
    v(-0.2em)
    align(left, text(size: 10pt)[Fonte: #fonte_padrao])
    if nota != none { align(left, par(justify: false, first-line-indent: 0pt, text(size: 10pt, nota))) }
  }),
)
#let tabela(corpo, legenda, nota: none) = figure(
  kind: table, supplement: [Tabela], caption: legenda, placement: auto,
  {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 0.08em)
    corpo
    v(0.2em)
    align(left, text(size: 10pt)[Fonte: #fonte_padrao])
    if nota != none { align(left, text(size: 10pt, nota)) }
  },
)

#show footnote.entry: it => {
  set text(size: 10pt)
  set par(first-line-indent: 0pt, leading: 0.08em, justify: false)
  it
}
#show raw.where(block: true): it => {
  set text(font: ("Liberation Mono", "DejaVu Sans Mono"), size: 7.5pt)
  set par(leading: 0.25em, justify: false, first-line-indent: 0pt)
  block(width: 100%, inset: (left: 0pt), it)
}

#let arl0 = [ARL#sub[0]]
#let arl1 = [ARL#sub[1]]

#import "tabelas.typ": *

// ---------------------------------------------------------------- título e autoria
#align(center)[
  #set par(first-line-indent: 0pt, justify: false)
  *GRÁFICOS DE CONTROLE PARA MÉTRICAS DE QUALIDADE DE PIPELINES DE DADOS:* um estudo de simulação com tendência, sazonalidade e autocorrelação
]
#v(0.6em)
#align(right)[
  #set par(first-line-indent: 0pt)
  #autor#footnote(numbering: "*")[Graduando(a) do curso de Bacharelado em Estatística da #instituicao. E-mail: #email. Artigo apresentado como requisito parcial para a conclusão do curso de Graduação em Estatística, #ano. Orientador(a): #orientador.]
]
#v(0.6em)

#simples[
  #set par(first-line-indent: 0pt)
  *Resumo:* Pipelines de dados costumam ser monitorados por limiares fixos, sem controle explícito da taxa de alarmes falsos. Este artigo avalia, por simulação de Monte Carlo, gráficos de controle de Shewhart, EWMA e CUSUM aplicados a uma métrica diária de qualidade de pipeline, o logaritmo do volume de linhas carregadas, gerada com tendência, sazonalidade semanal, efeito de fim de mês e erro autorregressivo. Todos os dados são simulados. Os gráficos foram aplicados à série original, à série dessazonalizada e aos resíduos de previsão de uma regressão com erro AR(1), e comparados a uma regra de variação semanal de 20%. Com 5.000 réplicas por cenário, estimou-se o comprimento médio de sequência sob controle (#arl0) com limites de livro-texto e, com limites calibrados para #arl0 = 370, o atraso de detecção de quatro falhas: degrau, deriva, aumento de variância e congelamento. Fora dos resíduos, o #arl0 realizado variou de 2 a cerca de 3.300, conforme a estrutura do processo; nos resíduos, ficou estável entre 223 e 299. A regra de 20% gerou um alarme falso a cada 8 a 14 dias e, calibrada, não detectou cargas parciais de até 21%. Os gráficos sobre os resíduos foram os únicos com desempenho consistente em todos os cenários, inclusive com tendência, e detectaram o congelamento em até sete dias com probabilidade de pelo menos 0,96. Conclui-se que métricas de qualidade de dados devem ser monitoradas pelos resíduos de um modelo da sua estrutura temporal, com limites calibrados para uma taxa de alarmes falsos explícita.

  *Palavras-chave:* controle estatístico de qualidade; qualidade de dados; pipelines de dados; gráficos de controle; autocorrelação.
]
#v(0.8em)
#align(center)[
  #set par(first-line-indent: 0pt, justify: false)
  *CONTROL CHARTS FOR DATA PIPELINE QUALITY METRICS:* a simulation study with trend, seasonality and autocorrelation
]
#v(0.6em)
#simples[
  #set par(first-line-indent: 0pt)
  *Abstract:* Data pipelines are usually monitored with fixed thresholds that give no explicit control over the false alarm rate. This article uses Monte Carlo simulation to evaluate Shewhart, EWMA and CUSUM control charts applied to a daily pipeline quality metric, the logarithm of the number of loaded rows, generated with trend, weekly seasonality, a month-end effect and autoregressive error. All data are simulated. The charts were applied to the original series, to the deseasonalized series and to the one-step-ahead forecast residuals of a regression with AR(1) errors, and compared with a 20% week-over-week change rule. With 5,000 replicates per scenario, the in-control average run length (#arl0) was estimated with textbook limits and, with limits calibrated to #arl0 = 370, the detection delay of four failures: step, drift, variance increase and frozen data. Outside the residual approach, the realized #arl0 ranged from 2 to about 3,300 depending on the process structure; on the residuals it stayed between 223 and 299. The 20% rule raised a false alarm every 8 to 14 days and, once calibrated, missed partial loads of up to 21%. Residual charts were the only ones with consistent performance across all scenarios, including trend, and detected frozen data within seven days with probability of at least 0.96. Data quality metrics should therefore be monitored through the residuals of a model of their time structure, with limits calibrated to an explicit false alarm rate.

  *Keywords:* statistical quality control; data quality; data pipelines; control charts; autocorrelation.
]

// ---------------------------------------------------------------- 1
= Introdução

Organizações dependem de dados que atravessam cadeias de processamento automatizadas, os chamados _pipelines_ de dados. Esses pipelines extraem registros de sistemas de origem, transformam-nos e carregam o resultado em repositórios analíticos, em geral em ciclos diários. Relatórios gerenciais, modelos preditivos e decisões operacionais consomem as tabelas resultantes, de modo que uma falha no pipeline se propaga para tudo o que vem depois.

Muitas dessas falhas são silenciosas: o processo termina sem erro, mas o conteúdo está errado. Uma carga parcial perde parte dos registros da origem; uma mudança na origem degrada aos poucos a completude da tabela; uma origem instável entrega volumes irregulares; um processo com defeito reentrega o mesmo _snapshot_ por vários dias. Em todos os casos, a falha só se torna visível quando alguém consome o dado incorreto. Por isso, monitorar métricas agregadas de cada carga, como o volume de linhas, a proporção de valores nulos e o atraso de atualização, tornou-se parte da operação de pipelines (Schelter _et al._, 2018; Breck _et al._, 2019; Tu _et al._, 2023).

Na prática, esse monitoramento costuma comparar a métrica do dia com um limiar definido manualmente, por exemplo, "alertar se o volume variar mais de 20% em relação ao mesmo dia da semana anterior". Um limiar desse tipo não informa com que frequência produzirá alarmes falsos nem que tamanho de falha consegue detectar. Limites apertados geram alarmes em excesso, que a equipe passa a ignorar; limites folgados deixam passar degradações pequenas e persistentes.

O controle estatístico de qualidade (CEQ) trata justamente do equilíbrio entre alarmes falsos e capacidade de detecção. Os gráficos de controle de Shewhart, de média móvel exponencialmente ponderada (EWMA, do inglês _exponentially weighted moving average_) e de soma cumulativa (CUSUM, do inglês _cumulative sum_) têm desempenho conhecido, medido pelo comprimento médio de sequência (ARL, do inglês _average run length_) (Montgomery, 2019). Esses resultados, porém, supõem observações independentes e identicamente distribuídas, e métricas de pipelines violam essa suposição: crescem ao longo do tempo, variam com o dia da semana e o fechamento do mês e são autocorrelacionadas. A literatura de CEQ sobre processos autocorrelacionados mostra que ignorar essa estrutura distorce o desempenho dos gráficos (Alwan; Roberts, 1988; Montgomery; Mastrangelo, 1991; Psarakis; Papaleonida, 2007).

Diante disso, a pergunta deste trabalho é: em métricas de pipelines de dados com tendência, sazonalidade e autocorrelação, aplicar gráficos de controle aos resíduos de um modelo de série temporal melhora o equilíbrio entre alarmes falsos e atraso de detecção, em comparação com a aplicação direta dos gráficos e com uma regra de limiar fixo?

O objetivo geral é comparar, por simulação de Monte Carlo, o desempenho de gráficos de controle aplicados a métricas de qualidade de pipelines de dados sob diferentes formas de tratar a estrutura temporal da métrica. Os objetivos específicos são:

+ propor um modelo de simulação para uma métrica diária de pipeline com tendência, efeito de dia da semana, efeito de fim de mês e erro autorregressivo;
+ definir quatro tipos de falha típicos de engenharia de dados e injetá-los nas séries simuladas;
+ medir o #arl0 dos gráficos de Shewhart, EWMA e CUSUM com limites de livro-texto, aplicados à série original, à série dessazonalizada e aos resíduos de um modelo, tendo uma regra de variação semanal como referência;
+ calibrar os métodos para o mesmo #arl0 e comparar o atraso de detecção (#arl1) e a probabilidade de detecção em até sete dias;
+ derivar recomendações práticas para o monitoramento de qualidade de dados.

O trabalho se justifica em duas frentes. Do ponto de vista prático, ferramentas de qualidade de dados expõem limiares sem informar a taxa de alarmes falsos que eles implicam; quantificar essa taxa e mostrar como controlá-la é uma contribuição direta para quem opera pipelines. Do ponto de vista estatístico, o trabalho leva um problema clássico do CEQ, o monitoramento de processos autocorrelacionados, para um domínio em que ele é pouco explorado. A escolha da simulação, em vez de dados de produção, permite conhecer o momento exato e a natureza de cada falha, o que raramente está registrado em dados reais; a avaliação de gráficos de controle por simulação é prática consolidada na área (Woodall; Montgomery, 1999).

O artigo está organizado em cinco seções. Após esta introdução, a seção 2 apresenta a fundamentação teórica; a seção 3 descreve o modelo de simulação, as falhas, os métodos e o delineamento dos experimentos; a seção 4 apresenta e discute os resultados; e a seção 5 traz as considerações finais.

// ---------------------------------------------------------------- 2
= Fundamentação teórica

Esta seção reúne os conceitos de qualidade de dados que delimitam a métrica estudada, os gráficos de controle comparados e os resultados da literatura sobre processos autocorrelacionados e estimação de parâmetros, que fundamentam as hipóteses do estudo.

== Qualidade de dados e monitoramento de pipelines

Qualidade de dados é a adequação dos dados ao uso pretendido. Wang e Strong (1996) organizam o conceito em dimensões percebidas pelos consumidores de dados, agrupadas nas categorias intrínseca, contextual, representacional e de acessibilidade. A norma ISO/IEC 25012 formaliza um modelo de características que inclui exatidão, completude, consistência e atualidade (International Organization for Standardization, 2008), e Batini _et al._ (2009) revisam metodologias de avaliação e melhoria da qualidade.

Em pipelines, parte dessas dimensões é acompanhada por métricas agregadas de cada execução. O volume de linhas carregadas reflete a completude no nível da carga; a proporção de nulos, a completude no nível do atributo; o atraso de atualização, a atualidade. Schelter _et al._ (2018) propõem verificações declarativas de qualidade em larga escala e a detecção de anomalias na série histórica dessas métricas. Breck _et al._ (2019) descrevem a validação de dados em pipelines de aprendizado de máquina, com estatísticas calculadas a cada novo lote. Tu _et al._ (2023) derivam automaticamente restrições de qualidade a partir das estatísticas de execuções anteriores de pipelines recorrentes e as avaliam em 2.000 pipelines de produção.

Este trabalho se concentra no monitoramento estatístico de uma métrica agregada ao longo do tempo. A validação registro a registro, por regras de esquema, domínio ou unicidade, é complementar e não é tratada aqui.

== Gráficos de controle

No CEQ, a variação de um processo é atribuída a causas comuns, inerentes ao processo, ou a causas especiais, que devem ser detectadas e removidas (Montgomery, 2019). O uso de gráficos de controle se divide em duas fases. Na Fase I, analisa-se um histórico para estabelecer o estado sob controle e estimar os parâmetros; na Fase II, monitoram-se as novas observações com os limites assim obtidos (Woodall; Montgomery, 1999).

O desempenho de um gráfico é descrito pelo comprimento de sequência, o número de observações até o primeiro alarme. Sua média sob controle, o #arl0, mede a frequência de alarmes falsos: quanto maior, mais raros eles são. Sua média sob uma condição fora de controle, o #arl1, mede a rapidez de detecção: quanto menor, melhor. A referência usual é #arl0 ≈ 370, valor associado aos limites de três desvios padrão de Shewhart sob normalidade. Em dados diários, isso equivale a cerca de um alarme falso por ano para cada métrica monitorada.

=== Gráfico de Shewhart para medidas individuais

Com uma observação por período, o gráfico de Shewhart sinaliza quando a observação padronizada $z_t = (x_t - hat(mu)) \/ hat(sigma)$ excede um limite $L$, em geral $L = 3$. O desvio padrão é estimado pela amplitude móvel média $overline("MR")$, como na @eq-mr, em que $d_2 = "1,128"$ é a constante para amplitudes de duas observações (Montgomery, 2019).

$ hat(sigma) = overline("MR") / d_2, quad overline("MR") = 1/(n-1) sum_(t=2)^n |x_t - x_(t-1)| $ <eq-mr>

O gráfico de Shewhart é eficaz para desvios grandes, mas pouco sensível a desvios pequenos e persistentes, porque cada decisão usa apenas a observação corrente.

=== Gráfico EWMA

O gráfico EWMA (Roberts, 1959) acumula a informação passada por meio da média ponderada da @eq-ewma, com $w_0 = 0$ e $0 < lambda lt.eq 1$. A variância de $w_t$ para $z_t$ independente com variância unitária é dada pela @eq-ewma-var, e o alarme ocorre quando $|w_t| > L sigma_w (t)$.

$ w_t = lambda z_t + (1 - lambda) w_(t-1) $ <eq-ewma>

$ sigma_w^2 (t) = lambda / (2 - lambda) [1 - (1 - lambda)^(2t)] $ <eq-ewma-var>

Valores pequenos de $lambda$ dão mais peso à história e aumentam a sensibilidade a desvios pequenos. Lucas e Saccucci (1990) tabelam combinações de $lambda$ e $L$ para diferentes valores de #arl0 e propõem a combinação de EWMA e Shewhart para cobrir desvios pequenos e grandes.

=== Gráfico CUSUM

O CUSUM tabular (Page, 1954) acumula os desvios que excedem uma folga $k$, separadamente para cima e para baixo, conforme a @eq-cusum. O alarme ocorre quando $max(C_t^+, C_t^-) > h$. Com $k = "0,5"$, o gráfico é eficiente para detectar desvios de um desvio padrão, e seu ARL pode ser obtido por cadeias de Markov (Brook; Evans, 1972).

$ C_t^+ = max(0, C_(t-1)^+ + z_t - k), quad C_t^- = max(0, C_(t-1)^- - z_t - k) $ <eq-cusum>

== Processos autocorrelacionados e efeito da estimação

Quando as observações têm autocorrelação positiva, a amplitude móvel subestima o desvio padrão do processo, os limites ficam estreitos e o #arl0 real cai muito abaixo do nominal (Harris; Ross, 1991; Montgomery; Mastrangelo, 1991). Alwan e Roberts (1988) propõem ajustar um modelo de série temporal e aplicar o gráfico aos resíduos de previsão um passo à frente, que são aproximadamente independentes quando o modelo está correto.

A abordagem dos resíduos tem um custo conhecido. Em um processo autorregressivo de ordem 1, AR(1), com coeficiente $phi > 0$, um degrau de tamanho $delta$ aparece no resíduo com tamanho $delta$ no primeiro período e $(1 - phi) delta$ nos seguintes, porque a previsão passa a incorporar o novo nível. Esse efeito de recuperação da previsão reduz a sensibilidade dos gráficos de resíduos à medida que $phi$ cresce (Superville; Adams, 1994; Wardell; Moskowitz; Plante, 1994). Lu e Reynolds (1999) compararam o EWMA aplicado aos resíduos e às observações originais de um processo AR(1) e concluíram que os dois têm desempenho semelhante com autocorrelação baixa ou moderada, com leve vantagem dos resíduos para autocorrelação alta e desvios grandes. Zhang (1998) propõe um EWMA com limites ajustados para dados estacionários, e Psarakis e Papaleonida (2007) revisam o conjunto de alternativas.

Métricas de pipelines acrescentam a essa autocorrelação uma estrutura determinística de tendência e calendário. A decomposição sazonal STL (Cleveland _et al._, 1990) e os modelos de regressão com erros autocorrelacionados (Box _et al._, 2015; Hyndman; Athanasopoulos, 2021) são formas usuais de representá-la; neste trabalho, adota-se a regressão com erro AR(1).

Por fim, os parâmetros usados na Fase II são estimados na Fase I, e o #arl0 condicional às estimativas varia entre históricos e, em média, se afasta do nominal, sobretudo com amostras pequenas (Jensen _et al._, 2006). O efeito é relevante aqui porque o modelo estima tendência e efeitos de calendário com um ano de dados e extrapola a tendência no monitoramento.

// ---------------------------------------------------------------- 3
= Metodologia

O estudo é quantitativo, do tipo experimento de simulação de Monte Carlo. *Todos os dados analisados são simulados*: nenhum dado de empresa, pessoa ou sistema real foi utilizado. Esta seção descreve o processo gerador, as falhas, os métodos comparados, o delineamento dos experimentos e os critérios de comparação.

== Processo gerador dos dados simulados

A métrica monitorada é $y_t$, o logaritmo do volume diário de linhas carregadas em uma tabela, gerada pela @eq-modelo, em que $d(t)$ é o dia da semana, $I_t$ indica o último dia do mês e $x_t$ é um processo AR(1) estacionário, definido na @eq-ar.

$ y_t = mu + beta t + s_(d(t)) + f I_t + x_t $ <eq-modelo>

$ x_t = phi x_(t-1) + a_t, quad a_t tilde.op N(0, sigma_a^2), quad sigma_a = sigma_x sqrt(1 - phi^2) $ <eq-ar>

A parametrização por $sigma_x$ mantém constante a variância marginal do ruído em todos os níveis de $phi$, de modo que o efeito da autocorrelação não se confunde com o da variabilidade. O uso do logaritmo torna os efeitos multiplicativos: uma variação de 0,08 em $y_t$ corresponde a cerca de 8% do volume. Os valores adotados estão na @tab-param. Eles foram escolhidos por plausibilidade, para representar uma tabela transacional típica, e não estimados de uma base específica.

#tabela(
  table(
    columns: (auto, auto, 1fr), align: (left, left, left), stroke: none, inset: (x: 4pt, y: 3pt),
    table.hline(stroke: 0.8pt),
    [Parâmetro], [Valor], [Interpretação],
    table.hline(stroke: 0.6pt),
    [$mu$], [$ln(10^6)$], [cerca de 1 milhão de linhas por dia],
    [$beta$], [0 ou 0,0005 por dia], [sem tendência ou crescimento de cerca de 20% ao ano],
    [$s_d$ (seg. a dom.)], [0; 0,02; 0,03; 0,02; 0,05; −0,35; −0,45], [volume de 30% a 36% menor no fim de semana],
    [$f$], [0,15], [cerca de 16% a mais no fechamento mensal],
    [$sigma_x$], [0,08], [variação diária típica de cerca de 8%],
    [$phi$], [0; 0,25; 0,5; 0,75], [de ausência a forte persistência],
    table.hline(stroke: 0.8pt),
  ),
  [Parâmetros do processo gerador da métrica simulada],
) <tab-param>

O calendário simulado começa em 1#super[o] de janeiro de 2024. A Fase I, usada para estimar os parâmetros, compreende os primeiros 365 dias; a Fase II, de monitoramento, vem em seguida. O @graf-serie mostra uma série simulada, e o @graf-fac, a função de autocorrelação (FAC) da série e do resíduo de uma decomposição STL. A FAC da série observada tem picos nas defasagens 7, 14, 21 e 28, efeito da sazonalidade semanal, e o resíduo STL ainda retém a autocorrelação de curto prazo do AR(1). Um gráfico de controle aplicado à série bruta trata essa estrutura previsível como se fosse sinal.

#grafico("figuras/01_serie_simulada.png", [Série simulada do logaritmo do volume diário e volume das primeiras oito semanas])  <graf-serie>

#grafico("figuras/01_fac.png", [Função de autocorrelação da série simulada e do resíduo da decomposição STL (Fase I)])  <graf-fac>

== Falhas simuladas

Foram definidas quatro falhas, descritas na @tab-falhas e ilustradas no @graf-falhas. Cada uma representa um defeito típico de pipeline e começa em um dia $tau$ da Fase II; as magnitudes estão em unidades de $sigma_x$. O degrau de $3 sigma_x$, por exemplo, corresponde a uma perda de cerca de 21% do volume ($1 - e^(-"0,24")$).

#tabela(
  table(
    columns: (auto, 1fr, auto, auto), align: (left, left, left, left), stroke: none, inset: (x: 4pt, y: 3pt),
    table.hline(stroke: 0.8pt),
    [Falha], [Interpretação no pipeline], [Forma, para $t gt.eq tau$], [Magnitudes],
    table.hline(stroke: 0.6pt),
    [Degrau], [carga parcial], [$y_t - delta sigma_x$], [$delta in {"0,5"; 1; 2; 3}$],
    [Deriva], [perda gradual de registros], [$y_t - delta sigma_x (t - tau + 1)$], [$delta in {"0,02"; "0,05"; "0,10"}$ por dia],
    [Variância], [origem instável], [$x_t$ multiplicado por $c$], [$c in {"1,5"; 2; 3}$],
    [Congelamento], [mesmo _snapshot_ reentregue], [$y_t = y_(tau - 1)$], [—],
    table.hline(stroke: 0.8pt),
  ),
  [Falhas injetadas nas séries simuladas],
) <tab-falhas>

#grafico("figuras/01_falhas.png", [Exemplos das quatro falhas injetadas a partir do início da Fase II]) <graf-falhas>

== Abordagens e gráficos comparados

Cada método combina uma forma de padronizar a métrica com um gráfico de controle. Todas as abordagens estimam seus parâmetros apenas com a Fase I e produzem uma estatística $z_t$ para cada dia da Fase II:

+ *direta*: $z_t = (y_t - overline(y)) \/ hat(sigma)$, com $overline(y)$ e $hat(sigma)$ (@eq-mr) calculados na Fase I; é o gráfico de medidas individuais aplicado sem tratamento algum;
+ *dessazonalizada*: subtrai-se de $y_t$ a média do seu dia da semana na Fase I, e $hat(sigma)$ é obtido pela amplitude móvel da série dessazonalizada; corresponde à prática de comparar cada dia com o mesmo dia da semana;
+ *resíduo do modelo*: ajusta-se por mínimos quadrados a regressão de $y_t$ em intercepto, $t$, indicadoras de dia da semana e indicadora de fim de mês; estima-se $hat(phi)$ nos resíduos $r_t$; e $z_t$ é o erro de previsão um passo à frente padronizado, conforme a @eq-residuo (Alwan; Roberts, 1988).

$ z_t = (r_t - hat(phi) r_(t-1)) / hat(sigma)_a $ <eq-residuo>

Sobre cada $z_t$ são aplicados os gráficos de Shewhart ($L = 3$), EWMA ($lambda = "0,2"$, com a variância exata da @eq-ewma-var) e CUSUM ($k = "0,5"$), todos bilaterais, o que resulta em nove métodos. O décimo método é a regra de variação semanal, que não usa a Fase I e sinaliza quando a estatística da @eq-regra excede 0,20, isto é, quando o volume varia mais de 20% em relação ao mesmo dia da semana anterior.

$ S_t = |exp(y_t - y_(t-7)) - 1| $ <eq-regra>

Todos os métodos foram escritos na forma "alarme quando $S_t > h$", em que $S_t$ é a estatística de cada gráfico e $h$, o limite. Essa forma separa a estatística do limite e permite calibrar $h$ sem simular novamente, como descrito a seguir.

== Delineamento dos experimentos

Foram conduzidos quatro experimentos, todos com 5.000 réplicas independentes por cenário.

*Experimento A — limites de livro-texto.* Os limites foram fixados para #arl0 = 370 sob observações independentes com distribuição normal padrão e parâmetros conhecidos: $h = 3$ para Shewhart (resultado exato, #arl0 = 370,4) e, para EWMA e CUSUM, limites obtidos por simulação com 10.000 réplicas, que resultaram em $L = "2,86"$ e $h = "4,77"$. O valor do CUSUM coincide com o tabelado na literatura para $k = "0,5"$ (Montgomery, 2019). Esses limites foram aplicados a nove cenários sob controle: um cenário de referência sem tendência, sem sazonalidade e com $phi = 0$, e as oito combinações de tendência (ausente ou presente) e $phi in {0; "0,25"; "0,5"; "0,75"}$. O horizonte de monitoramento foi de 4.000 dias.

*Experimento B — limites calibrados.* Para cada combinação de tendência e $phi$ e para cada método, o limite $h$ foi calibrado para #arl0 = 370 em um conjunto de réplicas sob controle e validado em um conjunto independente. Em seguida, mediu-se o desempenho sob cada falha iniciada no primeiro dia da Fase II ($tau = 1$, estado zero), com horizonte de 1.000 dias. Todas as falhas foram aplicadas sobre o mesmo ruído simulado (números aleatórios comuns), o que reduz a variância das comparações.

*Experimento C — estado estacionário.* Repetiu-se o experimento B com a falha iniciada após 60 dias sob controle ($tau = 61$), mantendo os limites calibrados. Mede-se o atraso condicional, isto é, o número de dias entre o início da falha e o alarme, nas réplicas sem alarme falso antes da falha.

*Experimento D — congelamento por dia da semana.* Como o congelamento repete o valor de um dia específico, o experimento C foi repetido para essa falha com início em cada um dos sete dias da semana, com $phi = "0,5"$ e sem tendência.

A calibração usa o máximo acumulado $M_t = max_(s lt.eq t) S_s$: o comprimento de sequência para um limite $h$ é o primeiro $t$ em que $M_t > h$. Como o ARL é não decrescente em $h$, o limite que produz #arl0 = 370 foi obtido por bissecção.

== Medidas de desempenho e critérios de comparação

Para cada método e cenário, foram calculados o ARL, seu erro padrão de Monte Carlo (o desvio padrão do comprimento de sequência dividido por $sqrt(5.000)$), a mediana do comprimento de sequência e a probabilidade de detecção em até sete dias, $P("RL" lt.eq 7)$, que traduz o desempenho em termos operacionais: detectar a falha na primeira semana.

O erro padrão relativo foi de no máximo 2,8% para o #arl0 do experimento A e de 1,8% na validação do experimento B; para o #arl1, a mediana foi de 0,8%. Diferenças menores que duas vezes o erro padrão não são interpretadas. Réplicas sem alarme no horizonte foram censuradas; quando mais de 1% das réplicas de uma célula foi censurado, o ARL reportado é um limite inferior e aparece marcado com asterisco nas tabelas.

== Síntese dos procedimentos

Em atendimento aos itens exigidos para a descrição metodológica:

+ período dos dados: calendário simulado iniciado em 1#super[o] de janeiro de 2024, com Fase I de 365 dias e Fase II de até 4.000 dias (#arl0) ou 1.000 dias (#arl1), acrescidos de 60 dias no experimento C;
+ unidade de análise: a observação diária da métrica de uma tabela, dentro de cada réplica; a unidade de replicação é a série simulada completa;
+ exclusões: nenhuma observação ou réplica foi excluída;
+ dados ausentes e valores extremos: não há ausentes, por construção; valores extremos não foram removidos, pois fazem parte das falhas que se deseja detectar;
+ pressupostos: inovações normais, processo AR(1) estacionário e Fase I sob controle; na abordagem dos resíduos, a forma funcional do modelo coincide com a do processo gerador, e apenas os parâmetros são estimados, o que representa o cenário mais favorável a essa abordagem;
+ critérios inferenciais: estimativas de Monte Carlo com erro padrão, comparação por diferenças superiores a duas vezes o erro padrão e indicação de censura;
+ software: Python 3.11.18, com NumPy 2.4.6 (Harris _et al._, 2020), SciPy 1.17.1, pandas 3.1.2, statsmodels 0.15.0 (Seabold; Perktold, 2010) e matplotlib 3.11.2, em cadernos Jupyter; semente aleatória fixa (20261206); o desenvolvimento do código e a redação contaram com apoio de inteligência artificial generativa (Claude, da Anthropic), conforme a declaração ao final do trabalho.

O código é reprodutível e acompanha testes automatizados que verificam resultados conhecidos, como o #arl0 de 370,4 do gráfico de Shewhart com $L = 3$, a recuperação de $phi$ e $sigma_a$ pelo estimador e a forma de cada falha. O núcleo do código está no Apêndice A.

// ---------------------------------------------------------------- 4
= Resultados e discussão

Os resultados são apresentados na ordem dos experimentos, precedidos de uma ilustração em uma única série. Em todas as tabelas e gráficos, os valores derivam de dados simulados.

== Ilustração em uma série

O @graf-cartas mostra uma série com $phi = "0,5"$, sem tendência, com um degrau de $2 sigma_x$ (cerca de 15% do volume) a partir do 91#super[o] dia da Fase II, monitorada com os limites de livro-texto. Na série direta, a amplitude móvel inclui os saltos de sexta para sábado e de domingo para segunda, o que infla $hat(sigma)$ e alarga os limites. O gráfico não deu alarme falso nos 90 dias sob controle, mas só detectou a falha 13 dias depois do início, e de forma intermitente, nos dias em que a queda se somou ao vale do fim de semana. Na série dessazonalizada ocorre o inverso: a autocorrelação faz a amplitude móvel subestimar $sigma_x$, e surgiram três alarmes falsos antes da falha. Nos resíduos, os três gráficos ficaram sem alarmes falsos e detectaram o degrau em 1 (Shewhart), 5 (EWMA) e 4 dias (CUSUM).

O painel de Shewhart sobre os resíduos também mostra o efeito de recuperação da previsão: o resíduo salta no primeiro dia da falha e depois volta a um patamar menor, próximo de $(1 - phi) delta$.

#grafico("figuras/02_cartas_exemplo.png", [Gráficos de controle aplicados a uma série simulada com degrau de $2 sigma_x$ a partir do 91#super[o] dia da Fase II], largura: 13.5cm, nota: [Nota: a linha tracejada é o limite $h$; a linha pontilhada vermelha marca o início da falha; os pontos vermelhos são alarmes.]) <graf-cartas>

== Alarmes falsos com limites de livro-texto

O @graf-heatmap apresenta o #arl0 realizado de cada método no experimento A. No cenário de referência, sem tendência, sazonalidade nem autocorrelação, as abordagens direta e dessazonalizada ficaram próximas do nominal, entre 335 e 402, o que confirma o funcionamento do código quando as suposições valem.

#grafico("figuras/04_heatmap_arl0_livro.png", [#arl0 realizado com limites de livro-texto, por método e cenário], nota: [Nota: valor nominal de 370; tons de azul indicam mais alarmes falsos que o nominal e tons de vermelho, menos.]) <graf-heatmap>

Fora da referência, a aplicação direta distorce o #arl0 nos dois sentidos, conforme previsto pela literatura. Sem tendência e com $phi = 0$, o EWMA e o CUSUM diretos tiveram #arl0 de cerca de 3.300 e 3.000: a sazonalidade infla $hat(sigma)$, e quase não há alarmes. Com o aumento de $phi$, o #arl0 cai até 39 ($phi = "0,75"$), porque a autocorrelação produz longas sequências do mesmo lado da média, que esses gráficos acumulam (Harris; Ross, 1991). A dessazonalização elimina a inflação de $hat(sigma)$, mas expõe o problema da autocorrelação, com #arl0 entre 5 e 8 para $phi = "0,75"$. Com tendência, as duas abordagens entram em colapso: o EWMA e o CUSUM têm #arl0 entre 2 e 19, pois a série se afasta de limites fixos à medida que cresce.

Nos resíduos, o #arl0 foi estável em todos os cenários, sem depender de $phi$ nem da tendência: de 287 a 299 no Shewhart, de 223 a 240 no EWMA e de 226 a 251 no CUSUM. O valor abaixo de 370 é o efeito da estimação dos parâmetros descrito por Jensen _et al._ (2006): a Fase I estima nove coeficientes de regressão, além de $phi$ e $sigma_a$, e o erro da tendência estimada se acumula na extrapolação. EWMA e CUSUM, por acumularem pequenos desvios persistentes, são mais afetados que o Shewhart.

A regra de 20% teve #arl0 entre 8 e 14 dias em todos os cenários, o que corresponde a dois a quatro alarmes falsos por mês para cada métrica monitorada. Em um ambiente com centenas de tabelas, isso significa alarmes diários, sem relação com falhas reais.

== Limites calibrados

A @tab-limites mostra os limites que levam cada método a #arl0 = 370. Na validação em amostra independente, todos os métodos ficaram com #arl0 entre 352 e 385, compatível com o alvo dado o erro de Monte Carlo.

#tabela(tab_limites, [Limites de livro-texto e limites calibrados para #arl0 = 370, por método e cenário]) <tab-limites>

Os limites dos resíduos praticamente não mudam com $phi$ ou com a tendência e ficam pouco acima dos de livro-texto, o que compensa o efeito de estimação. Já a regra semanal precisa de um limite de 0,38 a 0,41, isto é, de uma variação de cerca de 40%, para produzir um alarme falso por ano. Nas abordagens direta e dessazonalizada com tendência, os limites calibrados perdem significado prático: o CUSUM dessazonalizado precisa de $h$ superior a 600, e o alarme passa a depender apenas de quando a tendência acumulada atinge o limite.

== Detecção de falhas

A @tab-degrau e o @graf-degrau apresentam o #arl1 para o degrau no cenário sem tendência. Para degraus de $2 sigma_x$ e $3 sigma_x$, o EWMA sobre os resíduos foi o método mais rápido com $phi = 0$: #arl1 de 3,1 e 1,7 dias, contra 6,2 e 5,3 do EWMA direto. Com $delta = 3$, o EWMA dos resíduos manteve #arl1 abaixo de 2 dias em todos os níveis de $phi$, e a probabilidade de detecção em até sete dias foi de pelo menos 0,97.

#tabela(tab_degrau, [#arl1 (dias) para o degrau, cenário sem tendência, falha iniciada no primeiro dia da Fase II], nota: [Nota: \* mais de 1% das réplicas sem alarme em 1.000 dias; o valor é um limite inferior.]) <tab-degrau>

#grafico("figuras/04_arl1_degrau.png", [#arl1 para o degrau por magnitude, gráfico, abordagem e autocorrelação, cenário sem tendência], largura: 14.5cm) <graf-degrau>

A autocorrelação reduz a sensibilidade dos resíduos ao degrau, como previsto pelo efeito de recuperação da previsão (Wardell; Moskowitz; Plante, 1994). No Shewhart dos resíduos, o #arl1 para $delta = 2$ passou de 7,4 ($phi = 0$) para 14,6, 31,5 e 59,8 ($phi = "0,75"$). Para degraus pequenos com $phi$ alto, as abordagens direta e dessazonalizada calibradas superaram os resíduos: com $delta = 1$ e $phi = "0,75"$, o CUSUM teve #arl1 de 45,3 na série dessazonalizada, 49,1 na série direta e 124,3 nos resíduos. Lu e Reynolds (1999) relatam leve vantagem dos resíduos para autocorrelação alta e desvios grandes, o que também se observa aqui (#arl1 de 1,6 do EWMA dos resíduos contra 7,0 do EWMA direto, com $delta = 3$ e $phi = "0,75"$); para desvios pequenos com $phi$ alto, porém, a desvantagem dos resíduos foi maior do que a semelhança relatada por esses autores, diferença que merece investigação com outros valores de $lambda$. A vantagem das abordagens diretas, porém, depende de limites calibrados por simulação do processo verdadeiro, recurso que, na prática, exige justamente um modelo da série, e desaparece quando há tendência.

A regra semanal calibrada teve #arl1 entre 346 e 368 para todas as magnitudes, isto é, não detectou o degrau. A comparação com a semana anterior só enxerga o degrau nos primeiros sete dias, e o limite de cerca de 40% necessário para controlar os alarmes falsos está acima de um degrau de $3 sigma_x$, de cerca de 21%.

A @tab-var-deriva reúne os resultados para aumento de variância e deriva. No aumento de variância, o Shewhart dos resíduos foi o melhor método, com #arl1 de 7,9 e 7,6 dias para o fator 2, sem sensibilidade a $phi$; EWMA e CUSUM, desenhados para a média, foram mais lentos. A regra semanal teve desempenho intermediário nessa falha, a única em que se mostrou útil. Na deriva, os gráficos de controle tiveram desempenhos próximos entre si, entre 17,8 e 59,1 dias para $delta = "0,05" sigma_x$ por dia, com perda dos resíduos para $phi$ alto. A regra semanal teve #arl1 acima do próprio #arl0 (pelo menos 520 dias, com censura): a deriva desloca a variação semanal para baixo, e, como a variação relativa é assimétrica, um aumento de 40% exige um desvio em logaritmo menor que uma queda de 40%; a deriva para baixo reduz os alarmes do lado superior mais do que aumenta os do lado inferior.

#tabela(tab_var_deriva, [#arl1 (dias) para aumento de variância (fator 2) e deriva (0,05$sigma_x$ por dia), cenário sem tendência], nota: [Nota: \* mais de 1% das réplicas sem alarme em 1.000 dias; o valor é um limite inferior.]) <tab-var-deriva>

Com tendência no processo, apenas os resíduos mantiveram a capacidade de detecção: para o degrau de $2 sigma_x$, o EWMA dos resíduos teve #arl1 entre 3,0 e 10,6 dias, enquanto as abordagens direta e dessazonalizada tiveram #arl1 entre 620 e 693 dias, acima do próprio #arl0 de 370. Os limites calibrados dessas abordagens disparam quando a tendência de alta cruza o limite superior, e uma queda de volume atrasa esse cruzamento: a falha piora a detecção.

== Congelamento e dia da semana

O congelamento repete o valor de um dia específico, e a @tab-congelamento mostra que a detecção pelas abordagens que não modelam o calendário depende de qual dia foi congelado. Os gráficos sobre os resíduos detectaram o congelamento em até sete dias com probabilidade de pelo menos 0,96 para qualquer dia da semana, porque o valor congelado deixa de acompanhar o padrão semanal esperado pelo modelo. Na série direta, o Shewhart não detectou o congelamento em nenhum caso, já que o valor congelado está sempre dentro dos limites alargados pela sazonalidade. A regra semanal detectou bem a maioria dos dias, mas teve probabilidade de 0,67 quando o valor congelado era de um sábado.

#tabela(tab_congelamento, [Probabilidade de detecção do congelamento em até sete dias, por dia da semana do valor congelado ($phi = "0,5"$, sem tendência)]) <tab-congelamento>

== Estado estacionário

A @tab-estacionario compara o #arl1 com a falha no primeiro dia da Fase II (estado zero) e após 60 dias sob controle (estado estacionário). A principal diferença está no EWMA dos resíduos com degrau grande: com $delta = 3$, o #arl1 passou de 1,7 para 2,4 dias ($phi = 0$) e de 1,6 para 5,0 dias ($phi = "0,75"$). No estado zero, a variância exata do EWMA (@eq-ewma-var) é pequena nos primeiros dias, e o limite fica mais estreito, o que favorece a detecção imediata. No estado estacionário, essa vantagem desaparece: com $delta = 3$ e $phi = "0,75"$, o Shewhart direto (3,1 dias) e o CUSUM dos resíduos (3,9 dias) foram mais rápidos que o EWMA dos resíduos (5,0 dias). As demais conclusões se mantiveram: os resíduos continuam menos sensíveis a degraus pequenos com $phi$ alto, e a regra semanal continua sem detectar o degrau. Antes do início da falha, a proporção de réplicas com alarme falso nos 60 dias foi de 13% a 15% nos resíduos, próxima dos 15% esperados para #arl0 = 370, e chegou a 29% nas abordagens direta e dessazonalizada.

#tabela(tab_estacionario, [#arl1 (dias) para o degrau com falha no primeiro dia da Fase II (zero) e após 60 dias sob controle (estac.), cenário sem tendência], nota: [Nota: \* mais de 1% das réplicas sem alarme no horizonte; o valor é um limite inferior.]) <tab-estacionario>

== Implicações para o monitoramento de pipelines

Os resultados permitem avaliar as hipóteses que motivaram o estudo. A aplicação direta dos gráficos distorce o #arl0, mas nos dois sentidos, e não apenas para mais alarmes, como sugere a literatura voltada à autocorrelação positiva: a sazonalidade pode inflar $hat(sigma)$ e silenciar o gráfico. Os resíduos mantêm o #arl0 estável, porém abaixo do nominal, pelo efeito de estimação, o que se corrige com uma calibração simples dos limites. O EWMA e o CUSUM superam o Shewhart em desvios pequenos, e o Shewhart é o melhor para aumento de variância. E a autocorrelação reduz a sensibilidade dos resíduos a degraus, confirmando o efeito de recuperação da previsão.

Para quem opera pipelines, as recomendações são:

+ modelar a estrutura determinística da métrica (tendência e calendário) antes de aplicar qualquer gráfico, pois, sem isso, nenhum limite funciona;
+ abandonar regras de variação percentual fixa ou, ao menos, conhecer o #arl0 que elas implicam, já que a regra de 20% gera alarmes falsos várias vezes por mês e, calibrada, não detecta cargas parciais;
+ usar o EWMA sobre os resíduos como gráfico principal, combinado com um Shewhart sobre os mesmos resíduos para aumento de variância e saltos isolados, no espírito do esquema combinado de Lucas e Saccucci (1990);
+ calibrar os limites para o #arl0 desejado considerando a estimação dos parâmetros, por simulação ou reamostragem da Fase I;
+ escolher o #arl0 em função do número de métricas monitoradas, pois os alarmes falsos se somam entre tabelas.

// ---------------------------------------------------------------- 5
= Considerações finais

Este trabalho comparou, por simulação de Monte Carlo, gráficos de controle de Shewhart, EWMA e CUSUM aplicados a uma métrica diária de qualidade de pipeline de dados com tendência, sazonalidade e autocorrelação, sob três formas de tratar essa estrutura, e uma regra de variação semanal usada na prática. Todos os dados utilizados são simulados.

O objetivo geral foi atingido, e a pergunta de pesquisa tem resposta afirmativa, com uma ressalva. Aplicar os gráficos diretamente à métrica, ou apenas descontar o dia da semana, torna a taxa de alarmes falsos imprevisível, muito acima ou muito abaixo do nominal, e, com tendência, elimina a capacidade de detecção. A regra de 20% gera alarmes falsos várias vezes por mês e, calibrada para uma taxa aceitável, deixa de detectar cargas parciais. Os gráficos aplicados aos resíduos de uma regressão com erro AR(1) mantiveram o #arl0 estável em todos os cenários e detectaram degraus moderados, aumento de variância e congelamento de dados em poucos dias, independentemente do dia congelado. A ressalva é que, com autocorrelação alta, os resíduos perdem sensibilidade a degraus pequenos, como prevê a literatura, e que a vantagem do EWMA em degraus grandes observada no início do monitoramento não se mantém em estado estacionário.

O estudo tem limitações. O modelo dos resíduos tem a mesma forma do processo gerador, o que representa o cenário mais favorável a essa abordagem; feriados, mudanças de regime ou autocorrelação de ordem maior tendem a piorar seu desempenho. Os parâmetros foram mantidos fixos durante a Fase II, enquanto, na prática, modelos são reestimados periodicamente, o que reduz o erro de extrapolação da tendência, mas pode absorver falhas persistentes. Por fim, o estudo trata uma métrica por vez, e os parâmetros de simulação são plausíveis, não estimados de dados reais.

Como trabalhos futuros, sugerem-se: avaliar a robustez dos métodos a erros de especificação do modelo; incorporar a reestimação periódica dos parâmetros; estender a análise ao monitoramento conjunto de várias métricas, com gráficos multivariados; e aplicar o procedimento de forma semi-sintética a séries públicas reais, como as do _Numenta Anomaly Benchmark_ (Lavin; Ahmad, 2015), com as mesmas falhas injetadas.

// ---------------------------------------------------------------- referências
#heading(numbering: none)[Referências]

#{
  set par(first-line-indent: 0pt, justify: false, leading: 0.08em, spacing: 1.2em)
  [
ALWAN, L. C.; ROBERTS, H. V. Time-series modeling for statistical process control. *Journal of Business & Economic Statistics*, [_s. l._], v. 6, n. 1, p. 87-95, 1988.

BATINI, C. _et al._ Methodologies for data quality assessment and improvement. *ACM Computing Surveys*, New York, v. 41, n. 3, art. 16, 2009.

BOX, G. E. P. _et al._ *Time series analysis*: forecasting and control. 5. ed. Hoboken: Wiley, 2015.

BRECK, E. _et al._ Data validation for machine learning. _In_: CONFERENCE ON SYSTEMS AND MACHINE LEARNING, 2., 2019, Stanford. *Proceedings* [...]. [_S. l._]: SysML, 2019.

BROOK, D.; EVANS, D. A. An approach to the probability distribution of CUSUM run length. *Biometrika*, Oxford, v. 59, n. 3, p. 539-549, 1972.

CLEVELAND, R. B. _et al._ STL: a seasonal-trend decomposition procedure based on loess. *Journal of Official Statistics*, Stockholm, v. 6, n. 1, p. 3-73, 1990.

HARRIS, C. R. _et al._ Array programming with NumPy. *Nature*, London, v. 585, p. 357-362, 2020.

HARRIS, T. J.; ROSS, W. H. Statistical process control procedures for correlated observations. *The Canadian Journal of Chemical Engineering*, [_s. l._], v. 69, n. 1, p. 48-57, 1991.

HYNDMAN, R. J.; ATHANASOPOULOS, G. *Forecasting*: principles and practice. 3. ed. Melbourne: OTexts, 2021. Disponível em: https://otexts.com/fpp3/. Acesso em: 7 dez. 2026.

INTERNATIONAL ORGANIZATION FOR STANDARDIZATION. *ISO/IEC 25012:2008*: software engineering: software product quality requirements and evaluation (SQuaRE): data quality model. Geneva: ISO, 2008.

JENSEN, W. A. _et al._ Effects of parameter estimation on control chart properties: a literature review. *Journal of Quality Technology*, [_s. l._], v. 38, n. 4, p. 349-364, 2006.

LAVIN, A.; AHMAD, S. Evaluating real-time anomaly detection algorithms: the Numenta Anomaly Benchmark. _In_: IEEE INTERNATIONAL CONFERENCE ON MACHINE LEARNING AND APPLICATIONS, 14., 2015, Miami. *Proceedings* [...]. [_S. l._]: IEEE, 2015. p. 38-44.

LU, C.-W.; REYNOLDS, M. R. EWMA control charts for monitoring the mean of autocorrelated processes. *Journal of Quality Technology*, [_s. l._], v. 31, n. 2, p. 166-188, 1999.

LUCAS, J. M.; SACCUCCI, M. S. Exponentially weighted moving average control schemes: properties and enhancements. *Technometrics*, [_s. l._], v. 32, n. 1, p. 1-12, 1990.

MONTGOMERY, D. C. *Introduction to statistical quality control*. 8. ed. Hoboken: Wiley, 2019.

MONTGOMERY, D. C.; MASTRANGELO, C. M. Some statistical process control methods for autocorrelated data. *Journal of Quality Technology*, [_s. l._], v. 23, n. 3, p. 179-193, 1991.

PAGE, E. S. Continuous inspection schemes. *Biometrika*, Oxford, v. 41, n. 1/2, p. 100-115, 1954.

PSARAKIS, S.; PAPALEONIDA, G. E. A. SPC procedures for monitoring autocorrelated processes. *Quality Technology & Quantitative Management*, [_s. l._], v. 4, n. 4, p. 501-540, 2007. DOI: https://doi.org/10.1080/16843703.2007.11673168.

ROBERTS, S. W. Control chart tests based on geometric moving averages. *Technometrics*, [_s. l._], v. 1, n. 3, p. 239-250, 1959.

SCHELTER, S. _et al._ Automating large-scale data quality verification. *Proceedings of the VLDB Endowment*, [_s. l._], v. 11, n. 12, p. 1781-1794, 2018.

SEABOLD, S.; PERKTOLD, J. Statsmodels: econometric and statistical modeling with Python. _In_: PYTHON IN SCIENCE CONFERENCE, 9., 2010, Austin. *Proceedings* [...]. [_S. l._: _s. n._], 2010. p. 92-96.

SUPERVILLE, C. R.; ADAMS, B. M. An evaluation of forecast-based quality control schemes. *Communications in Statistics: Simulation and Computation*, [_s. l._], v. 23, n. 3, p. 645-661, 1994.

TU, D. _et al._ Auto-Validate by-History: auto-program data quality constraints to validate recurring data pipelines. _In_: ACM SIGKDD CONFERENCE ON KNOWLEDGE DISCOVERY AND DATA MINING, 29., 2023, Long Beach. *Proceedings* [...]. New York: ACM, 2023. DOI: https://doi.org/10.1145/3580305.3599776.

WANG, R. Y.; STRONG, D. M. Beyond accuracy: what data quality means to data consumers. *Journal of Management Information Systems*, [_s. l._], v. 12, n. 4, p. 5-33, 1996.

WARDELL, D. G.; MOSKOWITZ, H.; PLANTE, R. D. Run-length distributions of special-cause control charts for correlated processes. *Technometrics*, [_s. l._], v. 36, n. 1, p. 3-17, 1994.

WOODALL, W. H.; MONTGOMERY, D. C. Research issues and ideas in statistical process control. *Journal of Quality Technology*, [_s. l._], v. 31, n. 4, p. 376-386, 1999.

ZHANG, N. F. A statistical control chart for stationary process data. *Technometrics*, [_s. l._], v. 40, n. 1, p. 24-38, 1998.
  ]
}

// ---------------------------------------------------------------- apêndice
#pagebreak()
#heading(numbering: none)[Apêndice A – Núcleo do código de simulação]

#{
  set par(first-line-indent: 1.25cm)
  [O código completo, com os experimentos, os testes automatizados e os cadernos Jupyter que geram todas as tabelas e gráficos deste artigo, está disponível em #repositorio. A seguir, os quatro módulos centrais: geração da métrica simulada, injeção de falhas, abordagens de padronização e gráficos de controle.]
}

#let modulo(titulo, caminho) = {
  v(0.6em)
  block(sticky: true, text(weight: "bold", size: 10pt, titulo))
  raw(read(caminho), block: true)
}
#modulo([A.1 Geração da métrica simulada (`simulacao.py`)], "../src/ceq/simulacao.py")
#modulo([A.2 Falhas (`falhas.py`)], "../src/ceq/falhas.py")
#modulo([A.3 Abordagens de padronização (`abordagens.py`)], "../src/ceq/abordagens.py")
#modulo([A.4 Gráficos de controle e calibração (`cartas.py`)], "../src/ceq/cartas.py")
