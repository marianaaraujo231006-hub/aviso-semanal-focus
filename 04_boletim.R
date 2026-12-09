library(dplyr)
library(glue)
source("R/funcoes.R")

comparacao <- ler_comparacao()

if (!"Limiar" %in% names(comparacao)) {
  stop("A tabela em saidas/ é de uma versão antiga. Rode o 02_tratamento.R de novo.")
}

arquivos_graficos <- vapply(comparacao$Indicador, arquivo_grafico, character(1))
if (!all(file.exists(arquivos_graficos))) {
  stop("Gráficos não encontrados em saidas/. Rode o 03_visualizacao.R antes.")
}

fmt_br <- function(x, casas = 2, sinal = FALSE) {
  prefixo <- ifelse(sinal & x > 0, "+", "")
  paste0(
    prefixo,
    format(round(x, casas), nsmall = casas, decimal.mark = ",",
           big.mark = ".", trim = TRUE)
  )
}

fmt_data <- function(x) format(x, "%d/%m/%Y")

gerar_frase_indicador <- function(linha) {
  casas   <- ifelse(linha$Indicador %in% c("Selic", "Câmbio"), 2, 4)
  eh_taxa <- linha$Unidade == "%"
  ref     <- paste("ref.", linha$Referencia)

  valor <- function(x) {
    if (eh_taxa) paste0(fmt_br(x, casas), "%") else paste("R$", fmt_br(x, casas))
  }

  variacao <- function(x) {
    if (eh_taxa) {
      paste(fmt_br(x, casas, sinal = TRUE), "p.p.")
    } else {
      sinal <- if (x > 0) "+" else if (x < 0) "-" else ""
      paste0(sinal, "R$ ", fmt_br(abs(x), 2))
    }
  }

  ant     <- valor(linha$Mediana_anterior)
  atu     <- valor(linha$Mediana_atual)
  var_txt <- variacao(linha$Variacao)

  movimento <- if (linha$Variacao == 0) {
    glue("manteve-se em {atu}")
  } else {
    verbo <- switch(linha$Tendencia,
      "subiu" = "apresentou alta",
      "caiu"  = "apresentou queda",
      "manteve-se estável"
    )
    glue("{verbo}, passando de {ant} para {atu} ({var_txt})")
  }

  respondentes <- if (linha$Variacao_respondentes == 0) {
    glue("permaneceu em {linha$Respondentes_atual}")
  } else {
    glue("passou de {linha$Respondentes_anterior} para {linha$Respondentes_atual}")
  }

  acumulado <- if (!is.null(linha$Variacao_acum) && !is.na(linha$Variacao_acum)) {
    glue(" Em quatro semanas (desde {fmt_data(linha$Data_base)}), ",
         "a mediana variou {variacao(linha$Variacao_acum)}.")
  } else ""

  texto <- as.character(glue(
    "{linha$Indicador} ({ref}): entre {fmt_data(linha$Data_anterior)} e ",
    "{fmt_data(linha$Data_atual)}, a mediana das expectativas {movimento}. ",
    "O número de respondentes {respondentes}.{acumulado}"
  ))
  sub("\\.\\.$", ".", texto)
}

gerar_textos_boletim <- function(df) {
  frases <- vapply(seq_len(nrow(df)),
                   function(i) gerar_frase_indicador(df[i, ]),
                   character(1))
  names(frases) <- df$Indicador

  resumo <- glue_collapse(glue("{df$Indicador} ({df$Tendencia})"),
                          sep = ", ", last = " e ")

  datas_atuais    <- unique(df$Data_atual)
  datas_anteriores <- unique(df$Data_anterior)

  periodo <- if (length(datas_atuais) == 1 && length(datas_anteriores) == 1) {
    glue("entre as divulgações de {fmt_data(datas_anteriores)} e {fmt_data(datas_atuais)}")
  } else {
    "entre a última divulgação disponível de cada indicador e a anterior"
  }

  abertura <- glue(
    "Na comparação {periodo}, o Relatório Focus registrou o seguinte ",
    "comportamento nas medianas das expectativas de mercado: {resumo}."
  )

  list(abertura = as.character(abertura), frases = frases)
}

montar_cards <- function(df) {
  card <- function(linha) {
    casas   <- ifelse(linha$Indicador %in% c("Selic", "Câmbio"), 2, 4)
    eh_taxa <- linha$Unidade == "%"

    valor <- function(x) {
      if (eh_taxa) paste0(fmt_br(x, casas), "%") else paste("R$", fmt_br(x, casas))
    }

    delta <- function(x) {
      if (is.na(x)) return("—")
      if (eh_taxa) {
        paste(fmt_br(x, casas, sinal = TRUE), "p.p.")
      } else {
        sinal <- if (x > 0) "+" else if (x < 0) "-" else ""
        paste0(sinal, "R$ ", fmt_br(abs(x), 2))
      }
    }

    classe <- switch(linha$Tendencia, "subiu" = "sobe", "caiu" = "cai", "estavel")
    seta   <- switch(linha$Tendencia, "subiu" = "&#8593;", "caiu" = "&#8595;", "&#8212;")

    acumulado <- ""
    if (!is.null(linha$Variacao_acum) && !is.na(linha$Variacao_acum)) {
      acumulado <- paste0("<div class='card-linha'>Em 4 semanas: <b>",
                          delta(linha$Variacao_acum), "</b></div>")
    }

    paste0(
      "<div class='card ", classe, "'>",
      "<div class='card-titulo'>", linha$Indicador, "</div>",
      "<div class='card-ref'>Ref. ", linha$Referencia, "</div>",
      "<div class='card-valor'>", valor(linha$Mediana_atual),
      " <span class='seta ", classe, "'>", seta, "</span></div>",
      "<div class='card-linha'>Na semana: <b>", delta(linha$Variacao),
      "</b> (antes: ", valor(linha$Mediana_anterior), ")</div>",
      acumulado,
      "</div>"
    )
  }

  html <- vapply(seq_len(nrow(df)), function(i) card(df[i, ]), character(1))
  paste0("<div class='cards'>", paste(html, collapse = ""), "</div>")
}

textos_focus <- gerar_textos_boletim(comparacao)

if (!isTRUE(getOption("knitr.in.progress"))) {
  cat("\n", textos_focus$abertura, "\n\n", sep = "")
  for (frase in textos_focus$frases) cat("-", frase, "\n")
}