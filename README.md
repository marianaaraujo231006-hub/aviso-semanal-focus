# Aviso Semanal Focus

Projeto desenvolvido para a disciplina **REC3302 — Introdução a R**, da Faculdade de Economia, Administração e Contabilidade de Ribeirão Preto (FEA-RP/USP).

## 1. Sobre o projeto

O Aviso Semanal Focus coleta as expectativas de mercado divulgadas pelo Banco Central do Brasil (Relatório Focus) e compara a divulgação mais recente com a da semana anterior, para responder à pergunta: **o que mudou nas expectativas desta semana?**

O projeto tem caráter aplicado e didático. Ele não estima modelos nem faz previsões próprias: apenas organiza e compara as expectativas já divulgadas pelo Banco Central.

O produto final é o **boletim em Quarto** (`boletim_focus.qmd`, renderizado em `boletim_focus.html`), com texto automático, tabela comparativa e gráficos de evolução semanal para **IPCA, Selic, PIB Total e Câmbio**.

**Boletim online:**  https://marianaaraujo231006-hub.github.io/aviso-semanal-focus/

**Tutorial online:**  https://marianaaraujo231006-hub.github.io/aviso-semanal-focus/tutorial_focus.html

## 2. Fonte dos dados

Os dados vêm do Sistema Expectativas de Mercado do Banco Central do Brasil, pelo pacote `rbcb` e pela função `get_market_expectations()`.

Indicadores e períodos de referência:

- **IPCA:** expectativa para o ano de 2026 (parâmetro `ano_ref`).
- **PIB Total:** expectativa para o ano de 2026 (parâmetro `ano_ref`).
- **Câmbio:** expectativa para o ano de 2026 (parâmetro `ano_ref`), em R$/US$.
- **Selic:** expectativa para o ano de 2026 (parâmetro `ano_ref`).

Todas as análises usam `baseCalculo == 0`, para manter a comparabilidade.

## 3. Estrutura do projeto

```
aviso-semanal-focus/
├── 00_exploracao.R
├── 01_coleta.R
├── 02_tratamento.R
├── 03_visualizacao.R
├── 04_boletim.R
├── boletim_focus.qmd
├── boletim_focus.html
├── tutorial_focus.qmd
├── tutorial_focus.html
├── README.md
├── docs/
│   ├── index.html
│   └── tutorial_focus.html
├── R/
│   └── funcoes.R
├── dados/
│   ├── ipca_raw.csv
│   ├── selic_raw.csv
│   ├── pib_raw.csv
│   └── cambio_raw.csv
├── saidas/
│   ├── comparacao_semanal.csv
│   ├── tabela_comparativa.html
│   ├── grafico_ipca.png
│   ├── grafico_selic.png
│   ├── grafico_pib.png
│   ├── grafico_cambio.png
│   └── grafico_faixa_*.png
└── validacao/
    ├── secao_validacao.md
    └── prints/
        ├── validacao_23-10-26.png
        └── ...
```

- `00_exploracao.R`: exploração da estrutura dos dados e verificações de qualidade (valores faltantes, repetições, intervalos entre datas, reuniões do Copom ainda ativas). Não é necessário para gerar o aviso.
- `01_coleta.R`: consulta o Banco Central e grava os dados brutos em `dados/`.
- `02_tratamento.R`: lê os dados brutos, compara as duas últimas semanas de cada indicador e grava a tabela final em `saidas/comparacao_semanal.csv`.
- `03_visualizacao.R`: lê a tabela de comparação e gera a tabela formatada e os gráficos de evolução semanal em `saidas/`.
- `04_boletim.R`: lê a tabela de comparação e gera o texto automático do boletim (abertura e uma frase por indicador) com `glue()`. É chamado pelo `boletim_focus.qmd`.
- `boletim_focus.qmd`: documento Quarto que reúne os destaques da semana, a tabela comparativa, os gráficos e a metodologia. Gera o `boletim_focus.html`, que pode ser aberto direto no navegador.
- `tutorial_focus.qmd`: tutorial reprodutível em Quarto, que explica passo a passo como o aviso é construído (dados, datas e semanas, `lag()`, classificação, texto com `glue()` e validação). Gera o `tutorial_focus.html`. Deve ficar na raiz do projeto, ao lado de `dados/` e `R/`.
- `docs/`: cópias do boletim (`index.html`) e do tutorial (`tutorial_focus.html`) publicadas no GitHub Pages. Ao renderizar de novo, copie os HTML atualizados para esta pasta.
- `R/funcoes.R`: funções compartilhadas entre os scripts (leitura das bases, escolha da reunião da Selic, comparação entre semanas, gráficos e tabela formatada).
- `dados/`: bases brutas, sem alterações em relação ao que o Banco Central devolveu.
- `validacao/`: documento md apresentando validação dos dados adquiridos com os apresentados pelo Boletim Focus do Banco Central.

## 4. Metodologia de comparação

1. Para cada indicador, o código seleciona a **última divulgação de cada semana** (semana ISO) e fica com as **duas semanas mais recentes**.
2. As duas divulgações precisam ser **consecutivas**. Se houver menos de duas semanas disponíveis, ou se as datas estiverem a mais de 10 dias uma da outra, o código emite um aviso e **não faz a comparação**.
3. A variação é a diferença entre as medianas, calculada com `lag()`:

   **Variação = Mediana atual − Mediana anterior**

4. A classificação usa um limite de estabilidade (coluna `Limiar` da tabela de saída):
   - **taxas (IPCA, Selic e PIB Total):** 0,05 ponto percentual (parâmetro `limiar_taxas`);
   - **câmbio:** R$ 0,02 (parâmetro `limiar_cambio`).

   Resultado:
   - **subiu:** variação maior que o limite;
   - **caiu:** variação menor que o limite negativo;
   - **estável:** variação entre o limite negativo e o positivo, inclusive.

A variação é arredondada em 4 casas decimais antes da classificação, para evitar erros de arredondamento do computador.

## 5. Resultado da execução

Comparação entre as divulgações de 19 e 27 de novembro de 2026 (a sexta-feira, dia 20, foi feriado e não tem divulgação):

| Indicador | Referência | Mediana anterior | Mediana atual | Variação | Tendência |
|---|---|---:|---:|---:|---|
| IPCA | 2026 | 5,1505% | 5,1715% | +0,0210 p.p. | estável |
| Selic | 2026 | 13,75% | 13,75% | 0,0000 p.p. | estável |
| PIB Total | 2026 | 1,7018% | 1,6952% | −0,0066 p.p. | estável |
| Câmbio | 2026 | R$ 5,5500 | R$ 5,6000 | +R$ 0,0500 | subiu |

Estes números correspondem à execução registrada acima e podem não refletir as expectativas mais recentes. Para atualizar, execute os scripts novamente (seção 7).

Evolução semanal das expectativas (últimos 180 dias, última divulgação de cada semana):

<table>
  <tr>
    <td><img src="saidas/grafico_ipca.png" alt="Evolução semanal das expectativas do IPCA" width="100%"></td>
    <td><img src="saidas/grafico_selic.png" alt="Evolução semanal das expectativas da Selic" width="100%"></td>
  </tr>
  <tr>
    <td><img src="saidas/grafico_pib.png" alt="Evolução semanal das expectativas do PIB Total" width="100%"></td>
    <td><img src="saidas/grafico_cambio.png" alt="Evolução semanal das expectativas do Câmbio" width="100%"></td>
  </tr>
</table>

## 6. Validação

Foram realizados testes para verificar a confiabilidade dos resultados e o funcionamento do programa em diferentes situações.

### 6.1. Procedimentos de validação

A validação incluiu os seguintes procedimentos:

- **Conferência com o Banco Central:** comparação das medianas calculadas pelo script com os valores publicados no Sistema Expectativas de Mercado do BCB, utilizando os mesmos indicadores, períodos de referência e filtros.
- **Teste de datas de corte:** verificação de que o programa identifica corretamente as últimas divulgações semanais disponíveis, inclusive quando a data de corte não corresponde a uma sexta-feira.
- **Teste do critério de classificação:** utilização de dados simulados para verificar os limites de variação de ±0,05 p.p. e a classificação das expectativas como "subiu", "caiu" ou "estável".
- **Teste de ausência de dados:** verificação do comportamento do programa quando não existem divulgações suficientes para realizar uma comparação.

### 6.2. Resultados

Os testes permitiram identificar e corrigir um problema no tratamento da Selic quando não havia reuniões do Copom disponíveis para a data de corte.

De modo geral, os procedimentos permitiram verificar o funcionamento das principais regras do programa e sua capacidade de lidar com diferentes situações, inclusive casos em que não é possível realizar uma comparação.

### 6.3. Documentação complementar

Os procedimentos detalhados, resultados, evidências e limitações dos testes estão disponíveis no arquivo [`secao_validacao.md`](validacao/secao_validacao.md).

## 7. Requisitos e como executar

Só o `01_coleta.R` precisa de internet. As demais etapas rodam offline com os dados já salvos em `dados/`. Os pacotes usados em cada etapa:

| Etapa | Pacotes |
|---|---|
| `01_coleta.R` | `rbcb`, `dplyr` |
| `02_tratamento.R` | `dplyr` |
| `03_visualizacao.R` | `dplyr`, `gt`, `ggplot2` |
| `04_boletim.R` e `boletim_focus.qmd` | `dplyr`, `glue`, `gt` |

Instale os pacotes uma vez, no Console do R:

```r
install.packages(c("rbcb", "dplyr", "glue", "gt", "ggplot2"))
```

Execute os scripts a partir da pasta do projeto, nesta ordem:

```r
source("01_coleta.R")         # coleta e salva os dados em dados/
source("02_tratamento.R")     # compara as semanas e salva em saidas/
source("03_visualizacao.R")   # gera a tabela formatada e os gráficos
source("04_boletim.R")        # imprime o texto automático no Console
```

Depois, abra o `boletim_focus.qmd` e clique em **Render** (ou rode `quarto::quarto_render("boletim_focus.qmd")` no Console) para gerar o `boletim_focus.html`.

Quem só quiser gerar o aviso com os dados que já estão no repositório pode pular o `01_coleta.R` e não precisa do pacote `rbcb`.

Para testar a lógica com uma data passada, edite o parâmetro `data_corte` no início do `02_tratamento.R` (por exemplo, `"2026-10-23"`). Com `NULL`, o script usa a última data disponível. Os demais parâmetros (`ano_ref`, `limiar_taxas`, `limiar_cambio`) ficam no mesmo bloco.

Se o `04_boletim.R` avisar que a tabela em `saidas/` é de uma versão antiga, rode o `02_tratamento.R` de novo. Se avisar que faltam gráficos, rode o `03_visualizacao.R`.

## 8. Observações sobre os dados

- As bases contêm uma linha por dia útil. Nas verificações realizadas (`00_exploracao.R`), não há linhas repetidas nem semanas sem divulgação.

## 9. Evolução do projeto

O projeto foi construído de forma incremental, conforme a proposta inicial:

1. **Definição e ambiente:** pergunta de investigação, indicadores e repositório no GitHub.
2. **Coleta e exploração:** coleta via `rbcb` e verificação da estrutura dos dados.
3. **Tratamento e comparação:** variação semanal com `lag()` e classificação em subiu, caiu ou estável.
4. **Texto automático e publicação:** frases com `glue()` e boletim em Quarto, com tabela e gráficos. PIB Total e Câmbio foram incorporados à versão inicial, que tinha só IPCA e Selic.
5. **Validação e entrega:** conferência dos números com o site do Banco Central, [tutorial reprodutível](https://marianaaraujo231006-hub.github.io/aviso-semanal-focus/tutorial_focus.html) e apresentação.

## 10. Referências

Banco Central do Brasil. Sistema Expectativas de Mercado — dados do Relatório Focus.

Pacote R `rbcb`: consulta de dados econômicos do Banco Central do Brasil.