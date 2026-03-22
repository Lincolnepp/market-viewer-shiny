box::use(
  R6[R6Class],
  dplyr[
    left_join, mutate, bind_rows, arrange, desc, filter, slice_tail, summarise,
    first, last, n, group_by, ungroup, across, select
  ],
  tibble[tibble],
  purrr[map, compact],
  ../utils/constants,
  ../utils/time_utils
)

MarketDataService <- R6Class(
  "MarketDataService",
  public = list(
    provider = NULL,
    instrument_catalog = NULL,

    initialize = function(provider, instrument_catalog = constants$instrument_catalog) {
      self$provider <- provider
      self$instrument_catalog <- instrument_catalog
    },

    list_instruments = function(query = NULL) {
      self$provider$search_instruments(query)
    },

    list_choices = function() {
      catalog <- self$list_instruments()

      stats::setNames(
        catalog$symbol,
        paste0(catalog$symbol, " - ", catalog$name, " (", catalog$exchange, ")")
      )
    },

    get_default_symbols = function() {
      constants$default_symbols
    },

    get_instrument_details = function(symbols) {
      known <- self$instrument_catalog |>
        filter(symbol %in% symbols)

      unknown_symbols <- setdiff(symbols, known$symbol)

      if (!length(unknown_symbols)) {
        return(known)
      }

      remote_matches <- compact(map(unknown_symbols, function(symbol_value) {
        search_results <- self$provider$search_instruments(symbol_value)

        if (is.null(search_results) || !nrow(search_results)) {
          return(NULL)
        }

        exact_match <- search_results[toupper(search_results$symbol) == toupper(symbol_value), , drop = FALSE]

        if (!nrow(exact_match)) {
          return(NULL)
        }

        exact_match[1, c("symbol", "name", "exchange", "mic", "timezone", "currency")]
      }))

      remote_details <- if (length(remote_matches)) {
        bind_rows(remote_matches)
      } else {
        tibble()
      }

      still_unknown <- setdiff(
        unknown_symbols,
        if (nrow(remote_details)) remote_details$symbol else character()
      )

      unknown <- tibble(
        symbol = still_unknown,
        name = still_unknown,
        exchange = "Desconocida",
        mic = NA_character_,
        timezone = "UTC",
        currency = NA_character_
      )

      bind_rows(known, remote_details, unknown)
    },

    fetch_prices = function(symbols, from = Sys.Date() - 180) {
      message(
        "[MarketDataService] Fetch requested for symbols: ",
        paste(symbols, collapse = ", ")
      )

      results <- map(symbols, function(symbol) {
        message("[MarketDataService] Fetching symbol: ", symbol)
        tryCatch(
          {
            prices <- self$provider$get_prices(symbol = symbol, from = from)
            message("[MarketDataService] Symbol fetched successfully: ", symbol)
            list(symbol = symbol, data = prices, error = NULL)
          },
          error = function(error) {
            message("[MarketDataService] Symbol failed: ", symbol, " -> ", conditionMessage(error))
            list(symbol = symbol, data = NULL, error = conditionMessage(error))
          }
        )
      })

      valid_data <- compact(map(results, "data"))
      price_data <- if (length(valid_data)) bind_rows(valid_data) else tibble()

      instrument_details <- self$get_instrument_details(symbols)

      if (nrow(price_data)) {
        price_data <- price_data |>
          left_join(
            instrument_details |>
              select(symbol, exchange, mic, timezone, currency),
            by = "symbol"
          ) |>
          arrange(symbol, date)
      }

      error_values <- vapply(
        results,
        function(item) if (is.null(item$error)) NA_character_ else item$error,
        character(1)
      )

      errors <- tibble(
        symbol = vapply(results, function(item) item$symbol, character(1)),
        error = error_values
      ) |>
        filter(!is.na(error))

      list(
        prices = price_data,
        errors = errors,
        instruments = instrument_details
      )
    },

    build_summary = function(price_data) {
      if (is.null(price_data) || !nrow(price_data)) {
        message("[MarketDataService] No price data available to build summary")
        return(tibble())
      }

      message("[MarketDataService] Building summary for ", length(unique(price_data$symbol)), " symbols")

      price_data |>
        group_by(symbol, exchange, currency) |>
        summarise(
          points = n(),
          first_close = first(close),
          last_close = last(close),
          high_180d = max(high, na.rm = TRUE),
          low_180d = min(low, na.rm = TRUE),
          last_date = last(date),
          change_pct = ifelse(first_close > 0, (last_close / first_close) - 1, NA_real_),
          .groups = "drop"
        ) |>
        mutate(
          change_label = time_utils$format_percent(change_pct)
        ) |>
        arrange(desc(last_date))
    }
  )
)
