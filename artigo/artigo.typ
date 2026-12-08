// Artigo: gráficos de controle para métricas de qualidade de pipelines de dados
// Formatação: ABNT (NBR 6022, 6023, 6024, 6028 e 10520:2023) e normas tabulares do IBGE
// Compilar com:  .venv/bin/python artigo/gerar.py

// ---------------------------------------------------------------- dados de identificação
#let ph(x) = highlight(fill: rgb("#fff3a0"))[#x]
#let autor = [Pedro Henrique Araujo]
#let instituicao = [Centro Universitário FADERGS]
#let email = [pedro.araujo\@outlook.com]
#let orientador = [Profa. Ma. Sheila Motta Steffen do Nascimento]
#let repositorio = link("https://github.com/pedroaraujoh/ceq-pipelines-dados")[https://github.com/pedroaraujoh/ceq-pipelines-dados]
#let ano = "2026"

// ---------------------------------------------------------------- formatação
#set document(title: "Gráficos de controle para métricas de qualidade de pipelines de dados", author: "Pedro Henrique Araujo")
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
  block(width: 100%, above: 1.4em, below: 1.1em, sticky: true, {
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
#let grafico(caminho, legenda, largura: 15cm, nota: none, posicao: auto) = figure(
  kind: "grafico", supplement: [Gráfico], caption: legenda, placement: posicao,
  box(width: largura, {
    set par(first-line-indent: 0pt)
    image(caminho, width: 100%)
    v(-0.2em)
    align(left, text(size: 10pt)[Fonte: #fonte_padrao])
    if nota != none { align(left, par(justify: false, first-line-indent: 0pt, leading: 0.08em, text(size: 10pt, nota))) }
  }),
)
#let tabela(corpo, legenda, nota: none, posicao: auto) = figure(
  kind: table, supplement: [Tabela], caption: legenda, placement: posicao,
  {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 0.08em)
    corpo
    v(0.2em)
    align(left, text(size: 10pt)[Fonte: #fonte_padrao])
    if nota != none { align(left, par(first-line-indent: 0pt, text(size: 10pt, nota))) }
  },
)
#let quadro(corpo, legenda, posicao: auto) = figure(
  kind: "quadro", supplement: [Quadro], caption: legenda, placement: posicao,
  {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 0.08em)
    corpo
    v(0.2em)
    align(left, text(size: 10pt)[Fonte: #fonte_padrao])
  },
)
#let chamada = [Mais de 1% das réplicas sem alarme no horizonte; o valor é um limite inferior.]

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
  #autor#footnote(numbering: "*")[Graduando do curso de Bacharelado em Estatística do #instituicao. E-mail: #email. Artigo apresentado como requisito parcial para a conclusão do curso de Graduação em Estatística, #ano. Orientadora: #orientador.]
]
#v(0.6em)

#simples[
  #set par(first-line-indent: 0pt)
  *Resumo:* Pipelines de dados costumam ser monitorados por limiares fixos, sem saber com que frequência geram alarmes falsos. Este artigo compara, por simulação de Monte Carlo, os gráficos de controle de Shewhart e de soma cumulativa (CUSUM) aplicados ao volume diário de linhas carregadas por um pipeline, simulado com tendência, sazonalidade semanal, efeito de fim de mês e autocorrelação. Todos os dados são simulados. Os gráficos foram aplicados à série original e aos resíduos de previsão de um modelo de regressão com erro autorregressivo, e comparados a uma regra de variação semanal de 20%. Mediu-se o tempo médio até um alarme falso com os limites usuais dos livros-texto e, com limites ajustados para cerca de um alarme falso por ano, a rapidez de detecção de quatro falhas: carga parcial, perda gradual de registros, aumento de variância e dados congelados. Na série original, o tempo até um alarme falso variou de duas semanas a mais de oito anos, conforme o cenário; nos resíduos, ficou estável, embora abaixo do nominal. Com a regra de 20%, o primeiro alarme falso veio, em média, em menos de três semanas e, ajustada, a regra quase não detectou cargas parciais. Os gráficos sobre os resíduos foram os únicos gráficos de controle a manter o desempenho com tendência e os mais rápidos para aumento de variância e congelamento, mas perderam sensibilidade a quedas pequenas. Recomenda-se monitorar essas métricas pelos resíduos de um modelo da sua estrutura temporal, com limites ajustados para uma taxa de alarmes falsos conhecida.

  *Palavras-chave:* controle estatístico de qualidade; qualidade de dados; pipelines de dados; gráficos de controle; autocorrelação.
]
#v(0.8em)
#set text(lang: "en", region: none)
#align(center)[
  #set par(first-line-indent: 0pt, justify: false)
  *CONTROL CHARTS FOR DATA PIPELINE QUALITY METRICS:* a simulation study with trend, seasonality and autocorrelation
]
#v(0.6em)
#simples[
  #set par(first-line-indent: 0pt)
  *Abstract:* Data pipelines are usually monitored with fixed thresholds, without knowing how often they raise false alarms. This article uses Monte Carlo simulation to compare Shewhart and cumulative sum (CUSUM) control charts applied to the daily number of rows loaded by a pipeline, simulated with trend, weekly seasonality, a month-end effect and autocorrelation. All data are simulated. The charts were applied to the original series and to the one-step-ahead forecast residuals of a regression model with autoregressive errors, and compared with a rule that alerts when the volume changes by more than 20% from the previous week. The average time to a false alarm was measured with the usual textbook limits and, with limits adjusted to about one false alarm per year, the detection speed for four failures: partial load, gradual loss of records, variance increase and frozen data. On the original series, the time to a false alarm ranged from two weeks to more than eight years, depending on the scenario; on the residuals it was stable, although below nominal. With the 20% rule, the first false alarm came, on average, in less than three weeks and, once adjusted, the rule hardly detected partial loads. Residual charts were the only control charts whose performance held under trend and the fastest for variance increase and frozen data, but they lost sensitivity to small drops. The results support monitoring such metrics through the residuals of a model of their time structure, with limits adjusted to a known false alarm rate.

  *Keywords:* statistical quality control; data quality; data pipelines; control charts; autocorrelation.
]
#set text(lang: "pt", region: "br")

// ---------------------------------------------------------------- 1
= Introdução

Organizações dependem de dados que passam por cadeias automatizadas de processamento, os chamados pipelines de dados. Um pipeline extrai registros de sistemas de origem, transforma esses registros e carrega o resultado em repositórios analíticos, em geral uma vez por dia. Relatórios, modelos preditivos e decisões operacionais usam as tabelas resultantes. Uma falha no pipeline, portanto, se espalha para tudo o que vem depois.

Muitas dessas falhas são silenciosas. O processo termina sem erro, mas o conteúdo está errado. Uma carga parcial, por exemplo, perde parte dos registros da origem. Também acontece de uma mudança na origem ir reduzindo o volume aos poucos, de uma origem instável entregar volumes irregulares ou de um processo com defeito reentregar o mesmo _snapshot_ por vários dias. Em geral, o problema só aparece quando alguém usa o dado incorreto. Por isso, acompanhar métricas de cada carga, como o volume de linhas, a proporção de valores nulos e o atraso de atualização, tornou-se parte da operação de pipelines (Breck _et al._, 2019; Redyuk _et al._, 2021; Schelter _et al._, 2018; Tu _et al._, 2023).

Na prática, esse acompanhamento costuma comparar a métrica do dia com um limiar definido manualmente (Tu _et al._, 2023), por exemplo, alertar quando o volume variar mais de 20% em relação ao mesmo dia da semana anterior. Um limiar assim não informa com que frequência vai gerar alarmes falsos nem que tamanho de falha consegue detectar. Com limites apertados, chegam tantos alarmes que a equipe acaba ignorando. Com limites folgados, falhas pequenas e persistentes passam sem ser notadas.

É desse equilíbrio entre alarmes falsos e capacidade de detecção que trata o controle estatístico de qualidade (CEQ). Os gráficos de controle de Shewhart e de soma cumulativa (CUSUM, do inglês _cumulative sum_) têm desempenho conhecido, medido pelo comprimento médio de sequência (ARL, do inglês _average run length_) (Montgomery, 2019). Esses resultados, porém, supõem observações independentes e identicamente distribuídas, algo que métricas de pipelines dificilmente satisfazem. O volume carregado costuma acompanhar o crescimento da operação que gera os dados e o calendário de atividade (dias úteis, fins de semana, fechamento do mês), além de sofrer choques que duram alguns dias. A literatura de CEQ mostra que ignorar a autocorrelação distorce o desempenho dos gráficos (Alwan; Roberts, 1988; Montgomery; Mastrangelo, 1991; Psarakis; Papaleonida, 2007).

A pergunta deste trabalho é a seguinte. Em métricas de pipelines de dados com tendência, sazonalidade e autocorrelação, aplicar gráficos de controle aos resíduos de um modelo de série temporal melhora o equilíbrio entre alarmes falsos e atraso de detecção, em comparação com a aplicação direta dos gráficos e com uma regra de limiar fixo?

O objetivo geral é comparar, por simulação de Monte Carlo, o desempenho de gráficos de controle aplicados a uma métrica de qualidade de pipeline de dados, com e sem a modelagem da sua estrutura temporal. Os objetivos específicos são:

+ propor um modelo de simulação para uma métrica diária de pipeline com tendência, efeito de dia da semana, efeito de fim de mês e erro autorregressivo;
+ definir quatro tipos de falha típicos de engenharia de dados e inseri-los nas séries simuladas;
+ medir a taxa de alarmes falsos dos gráficos de Shewhart e CUSUM com limites de livro-texto, isto é, os valores tabelados para observações independentes, aplicados à série original e aos resíduos de um modelo, tendo uma regra de variação semanal como referência;
+ ajustar os limites de todos os métodos para a mesma taxa de alarmes falsos e comparar a rapidez com que detectam as falhas;
+ derivar recomendações práticas para o monitoramento de qualidade de dados.

Verificações de qualidade costumam ser expressas como restrições com limiares fixos (Schelter _et al._, 2018), que não informam a taxa de alarmes falsos que implicam. Medir essa taxa e mostrar como controlá-la já seria útil para quem opera pipelines. Há também um interesse estatístico, porque o trabalho leva um problema clássico do CEQ, o monitoramento de processos autocorrelacionados, para uma área em que ele é pouco explorado. Jones-Farmer, Ezell e Hazen (2014), ao propor gráficos de controle para a qualidade de dados, observam que as aplicações publicadas são poucas e quase sempre usam o gráfico de Shewhart. Optou-se pela simulação, e não por dados reais, porque ela permite saber exatamente quando e como cada falha começou, informação que raramente fica registrada em dados de produção. Avaliar gráficos de controle por simulação é prática comum na área (Woodall; Montgomery, 1999).

Além desta introdução, o artigo tem mais quatro seções. A seção 2 traz a fundamentação teórica, a seção 3 descreve o modelo de simulação, as falhas, os métodos e os experimentos, a seção 4 apresenta e discute os resultados e a seção 5 traz as considerações finais.

// ---------------------------------------------------------------- 2
= Fundamentação teórica

== Qualidade de dados e monitoramento de pipelines

Qualidade de dados é a adequação dos dados ao uso pretendido. Wang e Strong (1996) organizam o conceito em dimensões percebidas pelos usuários dos dados, e a norma ISO/IEC 25012, da International Organization for Standardization (ISO) e da International Electrotechnical Commission (IEC), define características como exatidão, completude, consistência e atualidade (International Organization for Standardization, 2008). Batini _et al._ (2009) revisam metodologias de avaliação e melhoria da qualidade.

Em pipelines, parte dessas dimensões é acompanhada por métricas de cada execução. O volume de linhas carregadas, por exemplo, reflete a completude da carga, e o atraso de atualização reflete a atualidade. Schelter _et al._ (2018) propõem verificações declarativas de qualidade em larga escala, e Breck _et al._ (2019) descrevem a validação de dados em pipelines de aprendizado de máquina. Redyuk _et al._ (2021) calculam estatísticas de cada lote ingerido e sinalizam lotes atípicos. Tu _et al._ (2023) derivam automaticamente restrições de qualidade a partir do histórico de execuções de 2.000 pipelines de produção. Mais perto do CEQ, Jones-Farmer, Ezell e Hazen (2014) tratam a produção de dados como um processo e propõem monitorá-la com gráficos de controle. Fora do CEQ, a detecção de anomalias em séries temporais reúne métodos de previsão, decomposição e aprendizado de máquina (Blázquez-García _et al._, 2022). Este trabalho fica no CEQ porque nele o desempenho é medido pelo ARL, que deixa explícita a taxa de alarmes falsos.

== Gráficos de controle

No CEQ, a variação de um processo é atribuída a causas comuns, inerentes ao processo, ou a causas especiais, que devem ser detectadas e removidas (Montgomery, 2019). O uso de gráficos de controle tem duas fases. Na Fase I, um histórico é analisado para estimar os parâmetros do processo sob controle. Na Fase II, as novas observações são monitoradas com os limites obtidos na Fase I (Woodall; Montgomery, 1999). Woodall e Montgomery (2014) apresentam um panorama mais recente da área.

O desempenho de um gráfico é descrito pelo comprimento de sequência (RL, do inglês _run length_), o número de observações até o primeiro alarme. A média do RL com o processo sob controle, o #arl0, mede a frequência de alarmes falsos e, por isso, deve ser alta. Já a média depois de uma falha, o #arl1, mede a rapidez de detecção e deve ser a menor possível. A referência usual é #arl0 ≈ 370, valor dos limites de três desvios padrão de Shewhart sob normalidade. Em dados diários, isso dá cerca de um alarme falso por ano para cada métrica monitorada.

=== Gráfico de Shewhart para medidas individuais

Com uma observação por período, o gráfico de Shewhart sinaliza quando a observação padronizada $z_t = (w_t - hat(mu)) \/ hat(sigma)$, em que $w_t$ é a observação do dia, fica fora do intervalo $plus.minus L$, em geral com $L = 3$. O desvio padrão é estimado pela amplitude móvel média (MR, do inglês _moving range_), a média das diferenças absolutas entre dias consecutivos, como na @eq-mr, em que $d_2 = "1,128"$ é uma constante tabelada (Montgomery, 2019).

$ hat(sigma) = overline("MR") / d_2, quad overline("MR") = 1/(n-1) sum_(t=2)^n |w_t - w_(t-1)| $ <eq-mr>

Como cada decisão usa só a observação do dia, o gráfico de Shewhart detecta bem desvios grandes, mas é pouco sensível a desvios pequenos e persistentes.

=== Gráfico CUSUM

O CUSUM tabular (Page, 1954) acumula os desvios que excedem uma folga $k$, separadamente para cima e para baixo, conforme a @eq-cusum, e sinaliza quando $max(C_t^+, C_t^-) > h$. Com $k = "0,5"$, o gráfico é eficiente para detectar desvios de um desvio padrão (Montgomery, 2019), e o seu ARL pode ser calculado por cadeias de Markov (Brook; Evans, 1972). Como acumula informação ao longo dos dias, o CUSUM detecta desvios pequenos mais rápido que o Shewhart. Lucas (1982) propõe, por isso, combinar os dois, com o CUSUM para desvios pequenos e limites de Shewhart para desvios grandes. Outra opção para desvios pequenos é o gráfico de média móvel exponencialmente ponderada (EWMA, do inglês _exponentially weighted moving average_) (Roberts, 1959), com desempenho parecido com o do CUSUM (Montgomery, 2019). Neste estudo, optou-se apenas pelo CUSUM.

$ C_t^+ = max(0, C_(t-1)^+ + z_t - k), quad C_t^- = max(0, C_(t-1)^- - z_t - k) $ <eq-cusum>

== Processos autocorrelacionados e efeito da estimação

Quando as observações têm autocorrelação positiva, a amplitude móvel subestima o desvio padrão do processo. Os limites ficam estreitos e o #arl0 real cai muito abaixo do nominal (Harris; Ross, 1991; Montgomery; Mastrangelo, 1991). Alwan e Roberts (1988) propõem ajustar um modelo de série temporal e aplicar o gráfico aos resíduos de previsão um passo à frente, que são aproximadamente independentes quando o modelo está correto. Métricas de pipelines somam a essa autocorrelação uma estrutura de tendência e calendário. Essa estrutura pode ser representada por decomposição sazonal (Cleveland _et al._, 1990) ou por modelos de regressão com erros autocorrelacionados (Box _et al._, 2015; Hyndman; Athanasopoulos, 2021). Este trabalho usa a regressão com erro autorregressivo de ordem 1, AR(1).

Aplicar o gráfico aos resíduos, porém, tem uma desvantagem já descrita na literatura. Em um processo AR(1) com coeficiente $phi > 0$, a previsão de cada dia parte do valor observado na véspera. Quando o nível cai de repente, o erro de previsão do primeiro dia é a queda inteira. Do segundo dia em diante, a previsão já parte de um valor mais baixo e o erro fica menor. Um degrau de tamanho $Delta$ aparece no resíduo com tamanho $Delta$ no primeiro dia e $(1 - phi) Delta$ nos seguintes. Com $phi = "0,75"$, uma queda de 10% aparece inteira no primeiro dia e como uma queda de apenas 2,5% depois. Esse efeito de recuperação da previsão reduz a sensibilidade dos gráficos de resíduos à medida que $phi$ cresce (Superville; Adams, 1994; Wardell; Moskowitz; Plante, 1994).

Há ainda o efeito da estimação. Os parâmetros usados na Fase II são estimados na Fase I, e o #arl0 real muda de um histórico para outro e, em média, se afasta do nominal (Jensen _et al._, 2006). No gráfico de medidas individuais, essa variação continua grande mesmo com centenas de observações na Fase I (Saleh _et al._, 2015). No modelo de regressão, a tendência estimada com um ano de dados também é estendida para o período de monitoramento, e um pequeno erro na inclinação vira um desvio cada vez maior com o passar dos dias.

A partir dessa literatura, foram formuladas três hipóteses:

+ aplicados diretamente à métrica, os gráficos de controle têm #arl0 distante do nominal (H1);
+ aplicados aos resíduos de um modelo da estrutura temporal, os gráficos mantêm o #arl0 próximo do nominal e estável entre cenários (H2);
+ com limites ajustados para o mesmo #arl0, os gráficos sobre os resíduos detectam as falhas mais rapidamente, exceto degraus pequenos com autocorrelação alta, pelo efeito de recuperação da previsão (H3).

// ---------------------------------------------------------------- 3
= Metodologia

O estudo é quantitativo, do tipo experimento de simulação de Monte Carlo. *Todos os dados analisados são simulados*, e nenhum dado de empresa, pessoa ou sistema real foi utilizado.

== Processo gerador dos dados simulados

A métrica monitorada é $y_t$, o logaritmo do volume diário de linhas carregadas em uma tabela, gerada pela @eq-modelo, em que $d(t)$ é o dia da semana, $I_t$ indica o último dia do mês e $x_t$ é um processo AR(1) estacionário, definido na @eq-ar.

$ y_t = mu + beta t + s_(d(t)) + f I_t + x_t $ <eq-modelo>

$ x_t = phi x_(t-1) + a_t, quad a_t tilde.op N(0, sigma_a^2), quad sigma_a = sigma_x sqrt(1 - phi^2) $ <eq-ar>

Com essa forma, a variância do ruído é a mesma, $sigma_x^2$, em todos os níveis de $phi$. Assim, o efeito da autocorrelação não se confunde com o da variabilidade. Como a métrica está em logaritmo, os efeitos são proporcionais, e uma variação de 0,08 em $y_t$ corresponde a cerca de 8% do volume. Os valores adotados estão na @tab-param. Eles foram escolhidos por plausibilidade, pensando em uma tabela transacional típica, e não estimados de uma base específica.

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
  posicao: none,
) <tab-param>

A Fase I, usada para estimar os parâmetros, compreende os primeiros 365 dias, e a Fase II, de monitoramento, vem em seguida. O @graf-serie mostra uma série simulada. O padrão semanal e as oscilações que duram alguns dias são estrutura previsível, mas um gráfico de controle aplicado à série bruta trata essa estrutura como se fosse sinal.

#grafico("figuras/01_serie_simulada.png", [Série simulada do logaritmo do volume diário e volume das primeiras oito semanas ($phi = "0,5"$, com tendência)])  <graf-serie>

== Falhas simuladas

Foram definidas quatro falhas, descritas no @quad-falhas e ilustradas no @graf-falhas. Cada uma representa um defeito típico de pipeline e começa em um dia $tau$ da Fase II. As magnitudes estão em unidades de $sigma_x$. O degrau de $3 sigma_x$, por exemplo, corresponde a uma perda de cerca de 21% do volume ($1 - e^(-"0,24")$).

#quadro(
  table(
    columns: (auto, 1fr, auto, auto), align: (left, left, left, left), stroke: 0.5pt, inset: (x: 4pt, y: 4pt),
    [*Falha*], [*Interpretação no pipeline*], [*Forma, para $t gt.eq tau$*], [*Magnitudes*],
    [Degrau], [carga parcial], [$y_t - delta sigma_x$], [$delta in {"0,5"; 1; 2; 3}$],
    [Deriva], [perda gradual de registros], [$y_t - delta sigma_x (t - tau + 1)$], [$delta in {"0,02"; "0,05"; "0,10"}$ por dia],
    [Variância], [origem instável], [$x_t$ multiplicado por $c$], [$c in {"1,5"; 2; 3}$],
    [Congelamento], [mesma cópia dos dados reentregue], [$y_t = y_(tau - 1)$], [não se aplica],
  ),
  [Falhas inseridas nas séries simuladas],
  posicao: none,
) <quad-falhas>

#grafico("figuras/01_falhas.png", [Exemplos das quatro falhas inseridas a partir do início da Fase II], largura: 13cm, posicao: none) <graf-falhas>

== Abordagens e gráficos comparados

Cada método combina uma forma de padronizar a métrica com um gráfico de controle. As duas formas de padronização estimam seus parâmetros apenas com a Fase I e produzem uma estatística $z_t$ para cada dia da Fase II:

+ *série direta*: $z_t = (y_t - overline(y)) \/ hat(sigma)$, com $overline(y)$ e $hat(sigma)$ calculados na Fase I e $hat(sigma)$ dado pela @eq-mr; é o gráfico de medidas individuais aplicado sem nenhum tratamento;
+ *resíduos do modelo*: ajusta-se por mínimos quadrados a regressão de $y_t$ em intercepto, $t$, indicadoras de dia da semana e indicadora de fim de mês, estima-se $hat(phi)$ nos resíduos $r_t$ dessa regressão e calcula-se $z_t$ como o erro de previsão um passo à frente padronizado (Alwan; Roberts, 1988).

Nos resíduos, $z_t$ é dado pela @eq-residuo. Em palavras, $hat(phi) r_(t-1)$ é a previsão do resíduo de hoje feita com o resíduo de ontem, e a diferença $r_t - hat(phi) r_(t-1)$ é o erro dessa previsão. Esse erro é dividido por $hat(sigma)_a$, o desvio padrão estimado das inovações (a parte imprevisível $a_t$ da @eq-ar), para ficar na escala de uma normal padrão.

$ z_t = (r_t - hat(phi) r_(t-1)) / hat(sigma)_a $ <eq-residuo>

Sobre cada $z_t$ são aplicados os gráficos de Shewhart e CUSUM ($k = "0,5"$), ambos bilaterais, o que dá quatro métodos. O quinto é a regra de variação semanal. Ela não usa a Fase I e sinaliza quando a estatística da @eq-regra passa de 0,20, ou seja, quando o volume varia mais de 20% em relação ao mesmo dia da semana anterior.

$ S_t = |exp(y_t - y_(t-7)) - 1| $ <eq-regra>

Todos os métodos foram escritos na forma "alarme quando $S_t > h$", em que $S_t$ é a estatística de cada gráfico ($|z_t|$ no Shewhart, $max(C_t^+, C_t^-)$ no CUSUM) e $h$ é o limite. No Shewhart, $h$ é o próprio $L$. Escrever assim permite ajustar $h$ sem simular de novo, como descrito a seguir.

== Delineamento dos experimentos

Foram conduzidos dois experimentos, ambos com 5.000 réplicas independentes por cenário.

*Experimento A — limites de livro-texto.* Os limites foram fixados para #arl0 = 370 sob observações independentes com distribuição normal padrão. Para o Shewhart, usou-se #box[$h = 3$] (resultado exato, #arl0 = 370,4). Para o CUSUM, o limite foi obtido por simulação com 10.000 réplicas, #box[$h = "4,79"$], valor compatível, dado o erro de simulação, com o tabelado de 4,77 para $k = "0,5"$ (Montgomery, 2019). Esses limites foram aplicados a nove cenários sob controle, com horizonte de monitoramento de 4.000 dias. Um deles é o cenário de referência, sem tendência, sem sazonalidade e com $phi = 0$. Os outros oito combinam tendência (ausente ou presente) e #box[$phi in {0; "0,25"; "0,5"; "0,75"}$]. Para investigar um dos resultados (seção 4.2), os quatro cenários sem tendência foram repetidos com as mesmas réplicas, mas com o modelo dos resíduos sem o termo de tendência.

*Experimento B — limites ajustados.* Para cada combinação de tendência e $phi$ e para cada método, o limite $h$ foi ajustado para #arl0 = 370 em 5.000 réplicas sob controle, com horizonte de 4.000 dias, e conferido em outras 5.000 réplicas independentes. Depois, mediu-se o desempenho sob cada falha, iniciada no primeiro dia da Fase II, com horizonte de 1.000 dias. Todas as falhas foram aplicadas sobre o mesmo ruído simulado (números aleatórios comuns), o que diminui a variância das comparações.

Nos dois experimentos, a data inicial de cada réplica foi sorteada entre os primeiros 365 dias de 2024. Com isso, o dia da semana e a posição no mês em que a Fase II começa (e, com ela, a falha) mudam de uma réplica para outra.

Como o #arl0 cresce com $h$, o limite que produz #arl0 = 370 foi encontrado por bissecção, dividindo sucessivamente ao meio o intervalo de busca até chegar ao valor de $h$ desejado.

== Medidas de desempenho e critérios de comparação

Para cada método e cenário, foram calculados o ARL, seu erro padrão de Monte Carlo (o desvio padrão do comprimento de sequência dividido por $sqrt(5.000)$) e a probabilidade de detecção em até sete dias, $P("RL" lt.eq 7)$. Esta última traduz o desempenho em termos práticos, como a chance de a falha ser detectada na primeira semana.

O erro padrão relativo do #arl0 foi de no máximo 1,7% no experimento A, nas células sem censura, e também de 1,7% na conferência do experimento B. Para o #arl1, a mediana foi de 1,1%. Esses erros não incluem a incerteza do ajuste dos limites. Por isso, diferenças menores que duas vezes o erro padrão não foram interpretadas.

Réplicas sem alarme no horizonte foram censuradas, ou seja, contadas com o comprimento do horizonte. Quando mais de 1% das réplicas de uma célula foi censurado, o ARL passa a ser um limite inferior. Isso é indicado pela chamada (1) nas tabelas, pelo sinal > no @graf-heatmap e por marcadores vazados no @graf-degrau.

== Síntese dos procedimentos

+ período dos dados: calendário simulado com data inicial sorteada, por réplica, entre os primeiros 365 dias de 2024, com Fase I de 365 dias e Fase II de até 4.000 dias (#arl0) ou 1.000 dias (#arl1);
+ unidade de análise: a observação diária da métrica de uma tabela, dentro de cada réplica; a unidade de replicação é a série simulada completa;
+ exclusões: nenhuma observação ou réplica foi excluída;
+ dados ausentes e valores extremos: não há ausentes, por construção; valores extremos não foram removidos, pois fazem parte das falhas que se deseja detectar;
+ pressupostos: inovações normais, processo AR(1) estacionário e Fase I sob controle; na abordagem dos resíduos, a forma do modelo coincide com a do processo gerador, e apenas os parâmetros são estimados, o que representa o cenário mais favorável a essa abordagem;
+ critérios inferenciais: estimativas de Monte Carlo com erro padrão, comparação por diferenças superiores a duas vezes o erro padrão e indicação de censura;
+ software: Python 3.11.18, com NumPy 2.4.6 (Harris _et al._, 2020), SciPy 1.17.1, pandas 3.1.2 e matplotlib 3.11.2, em cadernos Jupyter; semente aleatória fixa (20261206); o desenvolvimento do código e a redação contaram com apoio de inteligência artificial generativa (Claude, da Anthropic), conforme a declaração ao final do trabalho.

O código é reprodutível e tem testes automatizados que conferem resultados conhecidos, como o #arl0 de 370,4 do gráfico de Shewhart com $L = 3$, a recuperação de $phi$ e $sigma_a$ pelo estimador e a forma de cada falha. O núcleo do código está no Apêndice A.

// ---------------------------------------------------------------- 4
= Resultados e discussão

Antes dos experimentos, vale olhar um exemplo em uma única série. Em todas as tabelas e gráficos desta seção, os valores vêm de dados simulados.

== Exemplo em uma série

O @graf-cartas mostra uma série com $phi = "0,5"$, sem tendência, com um degrau de $2 sigma_x$ (cerca de 15% do volume) a partir do 91º dia da Fase II, monitorada com os limites de livro-texto. Na série direta, a amplitude móvel inclui os saltos de sexta para sábado e de domingo para segunda. Isso infla $hat(sigma)$ e alarga os limites. O Shewhart direto não deu alarme falso nos 90 dias sob controle, mas só detectou a falha no 13º dia, e de forma intermitente, nos dias em que a queda se somou ao vale do fim de semana. O CUSUM direto detectou no 7º dia. Nos resíduos, os dois gráficos ficaram sem alarmes falsos e detectaram o degrau no 1º (Shewhart) e no 4º dia (CUSUM). No painel do Shewhart sobre os resíduos dá para ver o efeito de recuperação da previsão. O resíduo salta para cerca de 2,3 no primeiro dia da falha e depois cai para um patamar de cerca de 1,15. A partir do segundo dia, a queda de $2 sigma_x$ aparece como $(1 - phi) dot 2 sigma_x = sigma_x$, que na escala de $hat(sigma)_a$ vale cerca de 1,15.

#grafico("figuras/02_cartas_exemplo.png", [Gráficos de controle aplicados a uma série simulada com degrau de $2 sigma_x$ a partir do 91º dia da Fase II], largura: 13.5cm, nota: [Nota: a linha tracejada é o limite $h$; a linha pontilhada vermelha marca o início da falha; os pontos vermelhos são alarmes.]) <graf-cartas>

== Alarmes falsos com limites de livro-texto

O @graf-heatmap apresenta o #arl0 de cada método no experimento A. No cenário de referência, sem tendência, sazonalidade nem autocorrelação, a série direta ficou com #arl0 de 402 (Shewhart) e 393 (CUSUM). Esses valores, um pouco acima de 370, refletem a estimação da média e de $hat(sigma)$ na Fase I (Saleh _et al._, 2015).

#grafico("figuras/04_heatmap_arl0_livro.png", [#arl0 com limites de livro-texto, por método e cenário], largura: 14cm, nota: [Nota: valor nominal de 370; tons de azul indicam mais alarmes falsos que o nominal e tons de vermelho, menos. O sinal > indica limite inferior (mais de 1% das réplicas sem alarme em 4.000 dias). i.i.d.: cenário de referência, com observações independentes e identicamente distribuídas; sem tend. e com tend.: processo sem e com tendência.]) <graf-heatmap>

Fora da referência, a aplicação direta distorceu o #arl0 tanto para cima quanto para baixo. Sem tendência e com $phi = 0$, o CUSUM direto teve #arl0 acima de 3.000, e 63% das réplicas não tiveram nenhum alarme em 4.000 dias. Nesse caso, a sazonalidade infla $hat(sigma)$ e o gráfico quase não sinaliza. Com o aumento de $phi$, o #arl0 caiu até 44 ($phi = "0,75"$). A autocorrelação produz longas sequências do mesmo lado da média, e o CUSUM acumula esses desvios (Harris; Ross, 1991). Com tendência, o CUSUM direto teve o primeiro alarme falso, em média, entre 14 e 22 dias, já que a série se afasta de limites fixos à medida que cresce. Depois disso, os alarmes ficam cada vez mais frequentes. O Shewhart direto foi menos afetado, mas ainda variou de 55 a 359.

Nos resíduos, o #arl0 variou pouco entre cenários, de 287 a 299 no Shewhart e de 226 a 250 no CUSUM, sem depender de forma relevante de $phi$ nem da tendência. Para entender por que ficou abaixo de 370, os cenários sem tendência foram repetidos sem o termo de tendência no modelo. Com isso, o #arl0 subiu para 346–361 no Shewhart e para 380–406 no CUSUM, perto do nominal. A diferença vem, portanto, do termo de tendência. Mesmo quando a tendência verdadeira é nula, a inclinação estimada com 365 dias tem algum erro. Projetado para a frente, esse erro desloca as previsões dia após dia, e o CUSUM, que acumula desvios pequenos e persistentes, sente mais. O efeito já aparece no primeiro ano, pois de 71% a 82% das réplicas tiveram o primeiro alarme falso nos primeiros 365 dias da Fase II. No Shewhart sobra um déficit pequeno, ligado à estimação dos demais parâmetros com um ano de dados (Saleh _et al._, 2015).

A regra de 20% teve #arl0 entre 11 e 19 dias em todos os cenários. O primeiro alarme falso chegou, em média, em menos de três semanas, e, como a regra não acumula informação, os seguintes vêm em ritmo parecido. Com centenas de tabelas monitoradas, haveria alarmes falsos praticamente todos os dias. Esse resultado depende da variabilidade da métrica. Com a variação diária típica de 8% adotada aqui, a diferença entre duas semanas já oscila em torno de 11%, e 20% fica a menos de dois desvios padrão. Em uma métrica mais estável, a mesma regra geraria bem menos alarmes.

== Limites ajustados

A @tab-limites mostra os limites que levam cada método a #arl0 = 370. Na conferência em amostra independente, todos os métodos ficaram com #arl0 entre 352 e 384. O menor valor, do CUSUM dos resíduos sem tendência e com $phi = 0$, está 3,3 erros padrão abaixo de 370. Entre 40 combinações de método e cenário, um desvio desse tamanho é aceitável, e os demais ficaram mais perto do alvo.

#tabela(tab_limites, [Limites de livro-texto e limites ajustados para #arl0 = 370, por método e cenário]) <tab-limites>

Os limites dos resíduos praticamente não mudam com $phi$ ou com a tendência e ficam pouco acima dos de livro-texto (cerca de 3,08 contra 3 no Shewhart e 5,4 contra 4,79 no CUSUM). Esse pequeno aumento compensa o efeito do termo de tendência visto na seção 4.2. Na série direta, ao contrário, o limite depende do cenário. No Shewhart, vai de 3,0 a 4,0. No CUSUM, vai de 3,9 a 8,3 sem tendência e de 210 a 274 com tendência. A regra semanal precisa de um limite de 0,37 a 0,41, ou seja, de uma variação de cerca de 40%, para produzir um alarme falso por ano. Na série direta com tendência, os limites ajustados perdem o sentido, porque o alarme passa a depender só de quando a tendência acumulada atinge o limite. No CUSUM, o primeiro alarme ocorre quase sempre perto do dia 370 (desvio padrão do comprimento de sequência de 14 a 28 dias), e #arl0 = 370 deixa de representar uma taxa de alarmes falsos.

== Detecção de falhas

A @tab-degrau e o @graf-degrau apresentam o #arl1 para o degrau no cenário sem tendência. Sem autocorrelação e com degraus de $2 sigma_x$ e $3 sigma_x$, os resíduos foram mais rápidos. O CUSUM dos resíduos teve #arl1 de 4,3 e 2,7 dias, contra 6,1 e 4,5 do CUSUM direto. No Shewhart, foram 7,5 e 2,2 dias nos resíduos, contra 10,5 e 4,7 na série direta. Com $delta = 3$, os gráficos dos resíduos detectaram o degrau em até sete dias com probabilidade de pelo menos 0,79 em todos os níveis de $phi$.

Em degraus pequenos, porém, o Shewhart direto foi mais rápido que o Shewhart dos resíduos mesmo sem autocorrelação. Com $delta = 1$ e $phi = 0$, o #arl1 foi de 44,9 contra 58,6 dias. Isso se deve à sazonalidade, já que com $phi = 0$ não há recuperação da previsão. Com $hat(sigma)$ inflado, o Shewhart direto só alarma nos vales de sábado e domingo, quase sempre pelo limite inferior, e na prática funciona como um gráfico para quedas. Como todos os degraus e derivas simulados são quedas, ele sai favorecido. Um aumento de volume do mesmo tamanho seria detectado bem mais tarde.

#tabela(tab_degrau, [#arl1 (dias) para o degrau, cenário sem tendência], nota: [(1) #chamada]) <tab-degrau>

#grafico("figuras/04_arl1_degrau.png", [#arl1 para o degrau por magnitude, gráfico, abordagem e autocorrelação, cenário sem tendência], largura: 13cm, nota: [Nota: marcadores vazados indicam limite inferior (mais de 1% das réplicas sem alarme em 1.000 dias).]) <graf-degrau>

A autocorrelação reduziu ainda mais a sensibilidade dos resíduos a degraus pequenos e moderados, como previsto pelo efeito de recuperação da previsão (Wardell; Moskowitz; Plante, 1994). No Shewhart dos resíduos, o #arl1 para $delta = 2$ passou de 7,5 ($phi = 0$) para 14,7, 31,8 e 59,3 dias ($phi = "0,75"$). Com $delta = 1$ e $phi = "0,75"$, a série direta foi mais rápida também no CUSUM, com #arl1 de 49,1 no CUSUM direto, contra pelo menos 124,5 no CUSUM dos resíduos. Nesse caso o CUSUM direto alarma tanto para cima quanto para baixo, e a diferença pode ser atribuída à recuperação da previsão.

O Shewhart dos resíduos com $delta = 3$ foi uma exceção. O #arl1 foi de 5,3 dias com $phi = "0,5"$ e de 4,1 com $phi = "0,75"$, menor com mais autocorrelação. O salto do primeiro dia, medido em unidades de $sigma_a$, é $delta \/ sqrt(1 - phi^2)$ e cresce com $phi$. Com um degrau grande, esse salto já basta para o alarme no primeiro dia. No CUSUM e nos degraus menores, o #arl1 sempre cresceu com $phi$.

A regra semanal ajustada praticamente não detectou o degrau. A probabilidade de detecção em até sete dias foi de no máximo 0,11, mesmo com $delta = 3$. Isso tem dois motivos. A comparação com a semana anterior só enxerga o degrau nos primeiros sete dias e, além disso, a variação percentual é assimétrica na escala dos logaritmos, em que o ruído é simétrico. Com o limite ajustado de cerca de 0,41, uma alta gera alarme quando $y_t - y_(t-7)$ passa de 0,34, mas uma queda só gera alarme abaixo de $-"0,53"$, o equivalente a perder 41% do volume. Como o ruído é igual nos dois sentidos, a maior parte dos alarmes falsos da regra vem de altas. O limite que controla esses alarmes acaba deixando as quedas pouco protegidas. O degrau de $3 sigma_x$ corresponde a uma diferença de 0,24, menos da metade de 0,53. Esse resultado vale para a regra na forma percentual, a mais usada na prática.

A @tab-outras reúne as demais falhas. No aumento de variância, o Shewhart dos resíduos foi o melhor método, com #arl1 de 7,7 a 7,9 dias para o fator 2, sem depender de $phi$. O CUSUM dos resíduos, pensado para desvios de média, levou cerca de 15,6 dias, e a regra semanal, de 16,5 a 21,7 dias. Os gráficos da série direta foram os mais lentos.

Na deriva de $delta = "0,05"$ por dia, os gráficos de controle tiveram #arl1 entre 21,1 e 59,0 dias. Sem autocorrelação, os quatro ficaram entre 21,1 e 31,7 dias. Com $phi = "0,75"$, o Shewhart dos resíduos ficou bem atrás (59,0 dias), e os demais ficaram entre 33,0 e 36,6. A regra semanal não detectou a deriva, com #arl1 de pelo menos 517 dias, acima do próprio #arl0. Ela só enxerga a variação de uma semana, que na deriva é pequena, e a queda contínua ainda reduz os alarmes de alta, que são a maioria dos alarmes da regra.

No congelamento, os gráficos dos resíduos detectaram a falha em 2,5 a 3,4 dias, em média, com probabilidade de detecção em até sete dias de pelo menos 0,99. O valor repetido deixa de acompanhar o padrão semanal esperado pelo modelo e logo chama a atenção. Já o Shewhart direto praticamente não detectou o congelamento, porque o valor repetido fica dentro dos limites alargados pela sazonalidade. Foi aqui que a regra semanal teve o seu melhor resultado. Ela detectou o congelamento na primeira semana em 79% a 86% das réplicas, contra 25% a 41% do CUSUM direto.

#tabela(tab_outras, [#arl1 (dias) para aumento de variância (fator 2), deriva (0,05$sigma_x$ por dia) e congelamento, cenário sem tendência], nota: [(1) #chamada]) <tab-outras>

Com tendência no processo, só os gráficos dos resíduos mantiveram o desempenho do cenário sem tendência. Isso era esperado, porque a regressão inclui o termo de tendência e os resíduos ficam iguais com ou sem crescimento, enquanto na série direta a tendência não é modelada. Para o degrau de $2 sigma_x$, o CUSUM dos resíduos teve #arl1 entre 4,3 e 15,4 dias, e a série direta, entre 610 e 688 dias, acima do próprio #arl0 de 370. Os limites ajustados da série direta disparam quando a tendência de alta cruza o limite superior, e uma queda de volume só atrasa esse cruzamento. Na deriva, os resíduos tiveram #arl1 de 21,1 a 58,7 dias, contra 83,5 a 198,6 da série direta. No congelamento, a série direta não detectou a falha na primeira semana em nenhuma réplica, enquanto os resíduos mantiveram probabilidade de pelo menos 0,98. A regra semanal também foi pouco afetada pela tendência, já que compara dias separados por uma semana. No aumento de variância, por exemplo, teve #arl1 de 16,9 a 22,4 dias.

== Implicações para o monitoramento de pipelines

A H1 foi confirmada, mas a distorção do #arl0 ocorreu nos dois sentidos, já que a sazonalidade pode inflar $hat(sigma)$ e deixar o gráfico quase sem alarmes. A H2 foi confirmada em parte. O #arl0 dos resíduos foi estável entre cenários, mas ficou abaixo do nominal por causa do termo de tendência do modelo.

A H3 se confirmou para aumento de variância, congelamento e qualquer falha com tendência. Nos degraus e derivas sem tendência, o resultado foi misto. Sem autocorrelação, o CUSUM dos resíduos foi o mais rápido em quase todos os casos, mas o Shewhart dos resíduos perdeu para o Shewhart direto nos degraus pequenos, já que este último vigia sobretudo quedas. Com $phi = "0,75"$, os resíduos foram mais lentos nos degraus pequenos e moderados e na deriva lenta e moderada, como a recuperação da previsão fazia esperar. Entre os gráficos, o CUSUM foi melhor em desvios pequenos e persistentes, e o Shewhart, no aumento de variância.

Com base nesses resultados, algumas sugestões podem ser feitas para quem monitora pipelines. A primeira é modelar a tendência e o calendário da métrica antes de aplicar um gráfico, já que, na série direta, os limites dependeram demais do cenário. A segunda é evitar regras de variação percentual fixa ou, pelo menos, conhecer o #arl0 que elas implicam. Neste estudo, com variação diária típica de 8%, a regra de 20% gerou o primeiro alarme falso em menos de três semanas e, depois de ajustada, quase não detectou cargas parciais. Também parece razoável usar o CUSUM sobre os resíduos para desvios persistentes e um Shewhart sobre os mesmos resíduos para aumento de variância e saltos grandes, como no esquema combinado de Lucas (1982), lembrando que os dois limites precisam ser ajustados em conjunto, porque dois gráficos juntos geram mais alarmes falsos que cada um isolado. Os limites devem ser ajustados para o #arl0 desejado e para o tempo em que o modelo ficará sem reestimação. Por fim, o #arl0 deve levar em conta o número de métricas monitoradas, porque os alarmes falsos se somam entre tabelas.

// ---------------------------------------------------------------- 5
= Considerações finais

Este trabalho comparou, por simulação, duas formas de aplicar os gráficos de controle de Shewhart e CUSUM a uma métrica diária de pipeline de dados (na série direta e nos resíduos de um modelo) e uma regra de variação semanal de 20%, comum na prática. Todos os dados utilizados são simulados.

O objetivo foi atingido. O principal resultado é que a estrutura da métrica precisa ser modelada antes de ela ser monitorada com gráficos de controle. Aplicados diretamente, os gráficos tiveram uma taxa de alarmes falsos que dependia da autocorrelação e da tendência e que, por isso, não pode ser conhecida de antemão. Houve cenários quase sem alarmes e outros em que o primeiro alarme falso veio em menos de três semanas. A regra de 20% gerou alarmes falsos com a mesma frequência e, quando ajustada para uma taxa aceitável, quase deixou de detectar cargas parciais. Nos resíduos do modelo, a taxa de alarmes falsos foi estável em todos os cenários, a capacidade de detecção se manteve com tendência e os gráficos foram os mais rápidos para aumento de variância e congelamento.

Na maior parte dos casos, a resposta à pergunta de pesquisa é positiva. A exceção são as quedas pequenas, em que os resíduos demoraram mais que a série direta com limites ajustados. Parte disso vem da recuperação da previsão, quando a autocorrelação é alta, e parte do fato de a série direta, por causa da sazonalidade, vigiar sobretudo quedas. Essa vantagem da série direta, porém, depende de limites que mudam muito de um cenário para outro (no CUSUM, de 3,9 a 274) e que só puderam ser ajustados porque o processo verdadeiro era conhecido. Nos resíduos, os limites ajustados ficaram perto dos de livro-texto em todos os cenários, e isso os torna utilizáveis na prática.

O estudo tem limitações. O modelo dos resíduos tem a mesma forma do processo que gerou os dados, o que favorece essa abordagem, e feriados, mudanças de regime e valores atípicos devem piorar seu desempenho. Os limites foram ajustados simulando o processo verdadeiro, o que não é possível na prática, e o ajuste só com os dados da Fase I não foi avaliado. O modelo também não foi reestimado durante o monitoramento. Todas as falhas de degrau e deriva foram quedas de volume, o que favorece métodos que vigiam sobretudo quedas. A variabilidade da métrica foi fixada em 8% ao dia, e o desempenho da regra de 20% depende desse valor. Foram testados apenas dois gráficos e duas formas de aplicá-los. Ficaram de fora o EWMA, o resíduo da decomposição sazonal, uma versão simétrica da regra semanal, o esquema combinado de Lucas (1982) e falhas iniciadas depois de um longo período sob controle. Além disso, o estudo trata uma métrica por vez, com parâmetros plausíveis, mas não estimados de dados reais.

Como continuidade, sugere-se ajustar os limites apenas com os dados da Fase I, por reamostragem, e incluir a reestimação periódica do modelo. Outros passos seriam simular aumentos de volume e outros níveis de variabilidade, comparar outros gráficos e formas de modelagem e aplicar o procedimento a séries públicas reais, como as do _Numenta Anomaly Benchmark_ (Lavin; Ahmad, 2015), com as mesmas falhas inseridas.

// ---------------------------------------------------------------- referências
#heading(numbering: none)[Referências]

#{
  set par(first-line-indent: 0pt, justify: false, leading: 0.08em, spacing: 1.2em)
  [
ALWAN, L. C.; ROBERTS, H. V. Time-series modeling for statistical process control. *Journal of Business & Economic Statistics*, [_s. l._], v. 6, n. 1, p. 87-95, 1988.

BATINI, C. _et al._ Methodologies for data quality assessment and improvement. *ACM Computing Surveys*, New York, v. 41, n. 3, art. 16, p. 1-52, 2009.

BLÁZQUEZ-GARCÍA, A. _et al._ A review on outlier/anomaly detection in time series data. *ACM Computing Surveys*, New York, v. 54, n. 3, art. 56, p. 1-33, 2022.

BOX, G. E. P. _et al._ *Time series analysis*: forecasting and control. 5. ed. Hoboken: Wiley, 2015.

BRECK, E. _et al._ Data validation for machine learning. _In_: CONFERENCE ON SYSTEMS AND MACHINE LEARNING, 2., 2019, Stanford. *Proceedings* [...]. [_S. l._]: SysML, 2019. Disponível em: https://mlsys.org/Conferences/2019/doc/2019/167.pdf. Acesso em: 7 dez. 2026.

BROOK, D.; EVANS, D. A. An approach to the probability distribution of CUSUM run length. *Biometrika*, Oxford, v. 59, n. 3, p. 539-549, 1972.

CLEVELAND, R. B. _et al._ STL: a seasonal-trend decomposition procedure based on loess. *Journal of Official Statistics*, Stockholm, v. 6, n. 1, p. 3-73, 1990.

HARRIS, C. R. _et al._ Array programming with NumPy. *Nature*, London, v. 585, n. 7825, p. 357-362, 2020.

HARRIS, T. J.; ROSS, W. H. Statistical process control procedures for correlated observations. *The Canadian Journal of Chemical Engineering*, [_s. l._], v. 69, n. 1, p. 48-57, 1991.

HYNDMAN, R. J.; ATHANASOPOULOS, G. *Forecasting*: principles and practice. 3. ed. Melbourne: OTexts, 2021. Disponível em: https://otexts.com/fpp3/. Acesso em: 7 dez. 2026.

INTERNATIONAL ORGANIZATION FOR STANDARDIZATION. *ISO/IEC 25012:2008*: software engineering: software product quality requirements and evaluation (SQuaRE): data quality model. Geneva: ISO, 2008.

JENSEN, W. A. _et al._ Effects of parameter estimation on control chart properties: a literature review. *Journal of Quality Technology*, [_s. l._], v. 38, n. 4, p. 349-364, 2006.

JONES-FARMER, L. A.; EZELL, J. D.; HAZEN, B. T. Applying control chart methods to enhance data quality. *Technometrics*, [_s. l._], v. 56, n. 1, p. 29-41, 2014.

LAVIN, A.; AHMAD, S. Evaluating real-time anomaly detection algorithms: the Numenta Anomaly Benchmark. _In_: IEEE INTERNATIONAL CONFERENCE ON MACHINE LEARNING AND APPLICATIONS, 14., 2015, Miami. *Proceedings* [...]. [_S. l._]: IEEE, 2015. p. 38-44.

LUCAS, J. M. Combined Shewhart-CUSUM quality control schemes. *Journal of Quality Technology*, [_s. l._], v. 14, n. 2, p. 51-59, 1982.

MONTGOMERY, D. C. *Introduction to statistical quality control*. 8. ed. Hoboken: Wiley, 2019.

MONTGOMERY, D. C.; MASTRANGELO, C. M. Some statistical process control methods for autocorrelated data. *Journal of Quality Technology*, [_s. l._], v. 23, n. 3, p. 179-193, 1991.

PAGE, E. S. Continuous inspection schemes. *Biometrika*, Oxford, v. 41, n. 1/2, p. 100-115, 1954.

PSARAKIS, S.; PAPALEONIDA, G. E. A. SPC procedures for monitoring autocorrelated processes. *Quality Technology & Quantitative Management*, [_s. l._], v. 4, n. 4, p. 501-540, 2007.

REDYUK, S. _et al._ Automating data quality validation for dynamic data ingestion. _In_: INTERNATIONAL CONFERENCE ON EXTENDING DATABASE TECHNOLOGY, 24., 2021, Nicosia. *Proceedings* [...]. [_S. l._]: OpenProceedings, 2021. p. 61-72. Disponível em: https://openproceedings.org/2021/conf/edbt/p79.pdf. Acesso em: 7 dez. 2026.

ROBERTS, S. W. Control chart tests based on geometric moving averages. *Technometrics*, [_s. l._], v. 1, n. 3, p. 239-250, 1959.

SALEH, N. A. _et al._ The difficulty in designing Shewhart $overline(X)$ and $X$ control charts with estimated parameters. *Journal of Quality Technology*, [_s. l._], v. 47, n. 2, p. 127-138, 2015.

SCHELTER, S. _et al._ Automating large-scale data quality verification. *Proceedings of the VLDB Endowment*, [_s. l._], v. 11, n. 12, p. 1781-1794, 2018.

SUPERVILLE, C. R.; ADAMS, B. M. An evaluation of forecast-based quality control schemes. *Communications in Statistics: Simulation and Computation*, [_s. l._], v. 23, n. 3, p. 645-661, 1994.

TU, D. _et al._ Auto-Validate by-History: auto-program data quality constraints to validate recurring data pipelines. _In_: ACM SIGKDD CONFERENCE ON KNOWLEDGE DISCOVERY AND DATA MINING, 29., 2023, Long Beach. *Proceedings* [...]. New York: ACM, 2023. DOI: https://doi.org/10.1145/3580305.3599776.

WANG, R. Y.; STRONG, D. M. Beyond accuracy: what data quality means to data consumers. *Journal of Management Information Systems*, [_s. l._], v. 12, n. 4, p. 5-33, 1996.

WARDELL, D. G.; MOSKOWITZ, H.; PLANTE, R. D. Run-length distributions of special-cause control charts for correlated processes. *Technometrics*, [_s. l._], v. 36, n. 1, p. 3-17, 1994.

WOODALL, W. H.; MONTGOMERY, D. C. Research issues and ideas in statistical process control. *Journal of Quality Technology*, [_s. l._], v. 31, n. 4, p. 376-386, 1999.

WOODALL, W. H.; MONTGOMERY, D. C. Some current directions in the theory and application of statistical process monitoring. *Journal of Quality Technology*, [_s. l._], v. 46, n. 1, p. 78-94, 2014.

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
