box::use(
  quantmod[getSymbols, Op, Hi, Lo, Cl, Ad, Vo],
  tibble[as_tibble, tibble],
  dplyr[filter, mutate, bind_rows, distinct, arrange],
  jsonlite[fromJSON],
  curl[curl_fetch_memory, new_handle]
)

create_yahoo_provider <- function(instrument_catalog, timeout_seconds = 20) {
  exchange_reference <- unique(
    instrument_catalog[, c("exchange", "mic", "timezone", "currency")]
  )

  normalize_exchange <- function(exchange_code = NA_character_, exch_display = NA_character_, symbol = NA_character_) {
    token <- toupper(trimws(exchange_code %||% ""))
    display <- toupper(trimws(exch_display %||% ""))
    normalized_symbol <- toupper(trimws(symbol %||% ""))

    if (grepl("\\.CL$", normalized_symbol)) {
      return("BVC")
    }

    if (grepl("\\.T$", normalized_symbol) || token %in% c("JPX", "TSE") || grepl("TOKYO", display)) {
      return("TSE")
    }

    if (grepl("\\.SA$", normalized_symbol) || token %in% c("SAO", "B3")) {
      return("B3")
    }

    if (grepl("\\.TO$", normalized_symbol) || token %in% c("TOR", "TSX")) {
      return("TSX")
    }

    if (grepl("\\.L$", normalized_symbol) || token %in% c("LSE", "LON") || grepl("LONDON", display)) {
      return("LSE")
    }

    if (grepl("\\.DE$", normalized_symbol) || token %in% c("GER", "XETR") || grepl("XETRA", display)) {
      return("XETRA")
    }

    if (token %in% c("NAS", "NMS", "NGM", "NCM", "NASDAQ")) {
      return("NASDAQ")
    }

    if (token %in% c("NYQ", "NYSE")) {
      return("NYSE")
    }

    if (token == "BVC" || grepl("COLOMBIA", display)) {
      return("BVC")
    }

    if (nzchar(token)) {
      token
    } else if (nzchar(display)) {
      exch_display
    } else {
      "Desconocida"
    }
  }

  lookup_exchange_field <- function(exchange_name, field_name, default = NA_character_) {
    matched <- exchange_reference[exchange_reference$exchange == exchange_name, field_name, drop = TRUE]

    if (!length(matched) || is.na(matched[[1]])) {
      if (exchange_name == "NYSE" && field_name == "mic") {
        return("XNYS")
      }

      if (exchange_name == "NYSE" && field_name == "timezone") {
        return("America/New_York")
      }

      if (exchange_name == "NYSE" && field_name == "currency") {
        return("USD")
      }

      default
    } else {
      matched[[1]]
    }
  }

  remote_search <- function(query) {
    if (is.null(query) || nchar(trimws(query)) < 2) {
      return(tibble())
    }

    search_url <- paste0(
      "https://query2.finance.yahoo.com/v1/finance/search?q=",
      utils::URLencode(trimws(query), reserved = TRUE),
      "&quotesCount=25&newsCount=0&enableFuzzyQuery=true&quotesQueryId=tss_match_phrase_query"
    )

    response <- tryCatch(
      {
        curl_fetch_memory(
          search_url,
          handle = new_handle(httpheader = c("User-Agent" = "Mozilla/5.0"))
        )
      },
      error = function(error) {
        message("[data_provider:yahoo] Remote search failed for '", query, "': ", conditionMessage(error))
        NULL
      }
    )

    if (is.null(response)) {
      return(tibble())
    }

    search_payload <- tryCatch(
      {
        fromJSON(rawToChar(response$content), simplifyDataFrame = TRUE)
      },
      error = function(error) {
        message("[data_provider:yahoo] Remote search JSON parse failed for '", query, "': ", conditionMessage(error))
        NULL
      }
    )

    if (is.null(search_payload) || is.null(search_payload$quotes) || !length(search_payload$quotes)) {
      return(tibble())
    }

    quotes <- as_tibble(search_payload$quotes)

    if (!nrow(quotes)) {
      return(tibble())
    }

    quotes <- quotes |>
      filter(toupper(quoteType %||% "") == "EQUITY" | tolower(typeDisp %||% "") == "equity")

    if (!nrow(quotes)) {
      return(tibble())
    }

    quotes$symbol <- as.character(quotes$symbol)
    quotes$name <- ifelse(
      !is.na(quotes$longname) & nzchar(quotes$longname),
      quotes$longname,
      ifelse(!is.na(quotes$shortname) & nzchar(quotes$shortname), quotes$shortname, quotes$symbol)
    )
    quotes$exchange <- vapply(
      seq_len(nrow(quotes)),
      function(index) {
        normalize_exchange(quotes$exchange[[index]], quotes$exchDisp[[index]], quotes$symbol[[index]])
      },
      character(1)
    )
    quotes$mic <- vapply(
      quotes$exchange,
      lookup_exchange_field,
      field_name = "mic",
      default = NA_character_,
      character(1)
    )
    quotes$timezone <- vapply(
      quotes$exchange,
      lookup_exchange_field,
      field_name = "timezone",
      default = "UTC",
      character(1)
    )
    quotes$currency <- vapply(
      quotes$exchange,
      lookup_exchange_field,
      field_name = "currency",
      default = NA_character_,
      character(1)
    )

    quotes |>
      filter(!is.na(symbol), nzchar(symbol)) |>
      dplyr::select(symbol, name, exchange, mic, timezone, currency) |>
      distinct(symbol, .keep_all = TRUE)
  }

  search_instruments <- function(query = NULL) {
    if (is.null(query) || !nzchar(trimws(query))) {
      return(instrument_catalog)
    }

    normalized_query <- tolower(trimws(query))

    local_matches <- instrument_catalog |>
      filter(
        grepl(normalized_query, tolower(symbol), fixed = TRUE) |
          grepl(normalized_query, tolower(name), fixed = TRUE) |
          grepl(normalized_query, tolower(exchange), fixed = TRUE)
      )

    bind_rows(local_matches, remote_search(query)) |>
      distinct(symbol, .keep_all = TRUE) |>
      arrange(exchange, name)
  }

  get_prices <- function(symbol, from) {
    message("[data_provider:yahoo] Starting download for ", symbol)

    setTimeLimit(elapsed = timeout_seconds, transient = TRUE)
    on.exit({
      setTimeLimit(cpu = Inf, elapsed = Inf, transient = FALSE)
      message("[data_provider:yahoo] Finished request for ", symbol)
    }, add = TRUE)

    raw_xts <- tryCatch(
      {
        getSymbols(
          Symbols = symbol,
          src = "yahoo",
          from = from,
          auto.assign = FALSE,
          warnings = FALSE
        )
      },
      error = function(error) {
        message_text <- conditionMessage(error)
        message("[data_provider:yahoo] Download error for ", symbol, ": ", message_text)

        if (grepl("HTTP error|timed out|Timeout|internet|resolve host|download|elapsed time limit", message_text, ignore.case = TRUE)) {
          stop(
            paste0(
              "No fue posible consultar Yahoo Finance para ", symbol,
              ". Revisa tu conexion a internet o intenta de nuevo mas tarde."
            ),
            call. = FALSE
          )
        }

        stop(
          paste0("Ticker invalido o no disponible en Yahoo Finance: ", symbol),
          call. = FALSE
        )
      }
    )

    if (NROW(raw_xts) == 0) {
      stop(
        paste0("No se encontraron datos historicos para el ticker: ", symbol),
        call. = FALSE
      )
    }

    message("[data_provider:yahoo] Download succeeded for ", symbol, " with ", NROW(raw_xts), " rows")

    prices <- as_tibble(
      data.frame(
        date = as.Date(zoo::index(raw_xts)),
        open = as.numeric(Op(raw_xts)),
        high = as.numeric(Hi(raw_xts)),
        low = as.numeric(Lo(raw_xts)),
        close = as.numeric(Cl(raw_xts)),
        adjusted = as.numeric(Ad(raw_xts)),
        volume = as.numeric(Vo(raw_xts))
      )
    )

    prices |>
      mutate(symbol = symbol, .before = 1)
  }

  list(
    id = "yahoo",
    search_instruments = search_instruments,
    get_prices = get_prices,
    timeout_seconds = timeout_seconds
  )
}

`%||%` <- function(left, right) {
  if (is.null(left)) right else left
}
