box::use(
  shiny[
    req, observe, observeEvent, renderText, renderUI, showNotification,
    reactiveVal,
    isolate,
    reactive,
    reactiveTimer
  ],
  ../services/market_data_service,
  ../services/exchange_status_service,
  ../models/app_state,
  ../modules/filters_module,
  ../modules/summary_module,
  ../modules/price_chart_module,
  ../modules/market_status_module,
  ../utils/constants,
  ../utils/data_providers,
  ../utils/time_utils
)

app_server <- function(input, output, session) {
  price_refresh_interval_ms <- 30000
  market_status_refresh_interval_ms <- 2000
  instrument_data <- constants$instrument_catalog[
    order(constants$instrument_catalog$exchange, constants$instrument_catalog$name),
  ]
  instrument_choices <- lapply(
    split(instrument_data, instrument_data$exchange),
    function(group_data) {
      stats::setNames(
        group_data$symbol,
        paste0(
          group_data$symbol,
          " - ",
          group_data$name,
          " (",
          group_data$exchange,
          ")"
        )
      )
    }
  )
  exchange_groups <- split(
    constants$instrument_catalog$symbol,
    constants$instrument_catalog$exchange
  )

  provider <- data_providers$create_yahoo_provider(constants$instrument_catalog)
  message("[app_server] Provider initialized: ", provider$id)

  market_service <- market_data_service$MarketDataService$new(
    provider = provider,
    instrument_catalog = constants$instrument_catalog
  )
  message("[app_server] MarketDataService initialized")

  exchange_service <- exchange_status_service$ExchangeStatusService$new(
    exchange_catalog = constants$exchange_catalog
  )
  message("[app_server] ExchangeStatusService initialized")

  state <- app_state$AppState$new(
    default_symbols = character()
  )
  message("[app_server] AppState initialized")

  is_loading <- reactiveVal(FALSE)
  message("[app_server] is_loading initialized: FALSE")

  filters <- filters_module$filters_server(
    id = "filters",
    choices = instrument_choices,
    exchange_groups = exchange_groups,
    search_fn = function(query) market_service$list_instruments(query)
  )

  price_refresh_clock <- reactiveTimer(price_refresh_interval_ms, session = session)
  market_status_refresh_clock <- reactiveTimer(market_status_refresh_interval_ms, session = session)

  normalized_symbols <- reactive({
    symbols <- unique(trimws(filters$selected_symbols()))
    symbols[nzchar(symbols)]
  })

  clear_visible_state <- function(reason) {
    message("[app_server] se limpio estado por: ", reason)
    state$set_selected_symbols(character())
    state$set_prices(NULL)
    state$set_summary(NULL)
    state$set_statuses(NULL)
    state$set_errors(NULL)
    state$set_last_updated(NULL)
  }

  update_market_status_only <- function(symbols, trigger = "market_status_tick") {
    message(
      "[app_server] update_market_status_only called with trigger=",
      trigger,
      " symbols=",
      paste(symbols, collapse = ", ")
    )

    if (!length(symbols)) {
      message("[app_server] market_status update omitido: sin tickers")
      return(invisible(NULL))
    }

    if (isTRUE(is_loading())) {
      message("[app_server] market_status update omitido: hay descarga en curso")
      return(invisible(NULL))
    }

    instrument_details <- market_service$get_instrument_details(symbols)
    status_table <- exchange_service$build_status_table(instrument_details)
    message("[app_server] actualizando rv$market_status (solo estado)")
    state$set_statuses(status_table)
    message("[app_server] actualizando rv$updated_at (solo estado)")
    state$set_last_updated(Sys.time())
    invisible(status_table)
  }

  load_market_data <- function(symbols, trigger = "unknown") {
    message(
      "[app_server] load_market_data called with trigger=",
      trigger,
      " symbols=",
      paste(symbols, collapse = ", ")
    )

    if (isTRUE(is_loading())) {
      message("[app_server] load_market_data skipped because is_loading is TRUE")
      return(invisible(NULL))
    }

    if (!length(symbols)) {
      message("[app_server] no hay tickers, no consultar")
      return(invisible(NULL))
    }

    is_loading(TRUE)
    message("[app_server] is_loading updated: TRUE")

    on.exit({
      is_loading(FALSE)
      message("[app_server] is_loading updated: FALSE")
    }, add = TRUE)

    tryCatch(
      {
        message("[app_server] antes de descargar")
        result <- market_service$fetch_prices(symbols)
        message("[app_server] descarga exitosa, n filas = ", nrow(result$prices))

        summary_table <- market_service$build_summary(result$prices)
        message("[app_server] Summary completed. Rows: ", nrow(summary_table))

        status_table <- exchange_service$build_status_table(result$instruments)
        message("[app_server] Exchange status completed. Rows: ", nrow(status_table))

        message("[app_server] actualizando rv$prices")
        state$set_prices(result$prices)
        message("[app_server] actualizando rv$summary")
        state$set_summary(summary_table)
        message("[app_server] actualizando rv$market_status")
        state$set_statuses(status_table)
        state$set_errors(result$errors)
        message("[app_server] actualizando rv$updated_at")
        state$set_last_updated(Sys.time())

        if (nrow(result$errors)) {
          showNotification(
            paste(
              "No se pudieron cargar algunos tickers:",
              paste(result$errors$symbol, collapse = ", ")
            ),
            type = "warning",
            duration = 7
          )
        }

        if (is.null(result$prices) || !nrow(result$prices)) {
          showNotification(
            "No se obtuvo ningun dato util. Verifica los tickers o tu conexion a internet.",
            type = "error",
            duration = 8
          )
        }

        invisible(result)
      },
      error = function(error) {
        message("[app_server] Fatal error while loading market data: ", conditionMessage(error))

        state$set_prices(tibble::tibble())
        state$set_summary(tibble::tibble())
        state$set_statuses(tibble::tibble())
        state$set_errors(
          tibble::tibble(
            symbol = paste(symbols, collapse = ", "),
            error = conditionMessage(error)
          )
        )
        state$set_last_updated(Sys.time())

        showNotification(
          paste("Fallo la descarga:", conditionMessage(error)),
          type = "error",
          duration = 8
        )

        invisible(NULL)
      }
    )
  }

  observeEvent(
    normalized_symbols(),
    {
      symbols <- normalized_symbols()
      message("[app_server] cambio de tickers detectado: ", paste(symbols, collapse = ", "))
      if (!length(symbols)) {
        clear_visible_state("el usuario borro todos los tickers")
        return(invisible(NULL))
      }

      state$set_selected_symbols(symbols)
      message("[app_server] inicia descarga por cambio de tickers")
      load_market_data(symbols, trigger = "symbols_changed")
      message("[app_server] termina descarga por cambio de tickers")
    },
    ignoreInit = TRUE
  )

  observeEvent(
    price_refresh_clock(),
    {
      symbols <- normalized_symbols()

      if (!length(symbols)) {
        message("[app_server] auto-refresh omitido: sin tickers")
        return(invisible(NULL))
      }

      if (isTRUE(is_loading())) {
        message("[app_server] auto-refresh omitido: ya hay una descarga en curso")
        return(invisible(NULL))
      }

      message(
        "[app_server] auto-refresh de precios cada ",
        price_refresh_interval_ms,
        "ms para: ",
        paste(symbols, collapse = ", ")
      )
      load_market_data(symbols, trigger = "price_auto_refresh")
    },
    ignoreInit = TRUE
  )

  observeEvent(
    market_status_refresh_clock(),
    {
      symbols <- normalized_symbols()

      if (!length(symbols)) {
        message("[app_server] auto-refresh de estado omitido: sin tickers")
        return(invisible(NULL))
      }

      message(
        "[app_server] auto-refresh de estado cada ",
        market_status_refresh_interval_ms,
        "ms para: ",
        paste(symbols, collapse = ", ")
      )
      update_market_status_only(symbols, trigger = "market_status_auto_refresh")
    },
    ignoreInit = TRUE
  )

  summary_module$summary_server(
    id = "summary",
    summary_data = state$summary
  )

  price_chart_module$price_chart_server(
    id = "price_chart",
    prices_data = state$prices
  )

  market_status_module$market_status_server(
    id = "market_status",
    status_data = state$statuses
  )

  output$last_updated <- renderText({
    time_utils$format_timestamp(
      state$last_updated(),
      timezone = "America/Bogota"
    )
  })

  output$market_pulse <- renderUI({
    statuses <- state$statuses()

    if (is.null(statuses) || !nrow(statuses)) {
      return(
        shiny::div(
          class = "metric-pill",
          shiny::span(class = "metric-pill-label", "Pulso de mercado"),
          shiny::span(class = "metric-pill-value", "Sin seguimiento activo")
        )
      )
    }

    open_count <- sum(statuses$status == "Abierta", na.rm = TRUE)
    closed_count <- nrow(statuses) - open_count

    shiny::div(
      class = "metric-pill",
      shiny::span(class = "metric-pill-label", "Pulso de mercado"),
      shiny::span(
        class = "metric-pill-value",
        paste(open_count, "abiertas /", closed_count, "cerradas")
      )
    )
  })

  output$error_banner <- renderUI({
    errors <- state$errors()

    if (is.null(errors) || !nrow(errors)) {
      if (is.null(state$prices()) && !length(state$selected_symbols())) {
        return(
          bslib::card(
            class = "dashboard-card section-card",
            shiny::div(
              class = "banner-shell",
              shiny::strong("Panel en espera"),
              shiny::p("Selecciona activos o busca una empresa. El radar de mercado y el chart se actualizaran en segundo plano.")
            )
          )
        )
      }

      if (!is.null(state$prices()) && !nrow(state$prices())) {
        return(
          bslib::card(
            class = "dashboard-card section-card",
            shiny::div(
              class = "banner-shell",
              shiny::strong("Sin datos"),
              shiny::p("La consulta no devolvio precios. Revisa los tickers seleccionados o la conexion a internet.")
            )
          )
        )
      }

      return(NULL)
    }

    bslib::card(
      class = "dashboard-card section-card",
      shiny::div(
        class = "banner-shell",
        shiny::strong("Tickers con error"),
        shiny::tags$ul(
          lapply(seq_len(nrow(errors)), function(index) {
            shiny::tags$li(
              paste(errors$symbol[[index]], "-", errors$error[[index]])
            )
          })
        )
      )
    )
  })
}
