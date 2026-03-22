box::use(
  shiny[
    NS, moduleServer, selectizeInput, p, reactive,
    actionButton, observeEvent, updateSelectizeInput,
    textInput, debounce, reactiveVal, updateTextInput,
    isolate
  ],
  bslib[card]
)

filters_ui <- function(id, choices = NULL, selected = NULL, exchange_groups = list()) {
  ns <- NS(id)
  exchange_names <- ordered_exchange_names(names(exchange_groups) %||% character())
  local_catalog_count <- length(unique(unname(unlist(choices %||% character(), use.names = FALSE))))

  card(
    class = "dashboard-card section-card filter-card",
    full_screen = FALSE,
    style = "height: 100%;",
    shiny::h4("Explorar"),
    shiny::tags$script(
      shiny::HTML(
        sprintf(
          "
          function clearMarketViewerSymbols() {
            var el = $('#%s');
            if (el.length && el[0].selectize) {
              el[0].selectize.clear(true);
              el[0].selectize.setValue([], true);
            }
          }
          $(document).on('shiny:connected', function() {
            clearMarketViewerSymbols();
            setTimeout(clearMarketViewerSymbols, 100);
            setTimeout(clearMarketViewerSymbols, 500);
          });
          ",
          ns("symbols")
        )
      )
    ),
    p("Explora una biblioteca curada por mercado y amplia la busqueda con resultados remotos de Yahoo Finance."),
    shiny::div(
      class = "filter-signal-row",
      shiny::div(
        class = "filter-signal",
        shiny::span(class = "filter-signal-label", "Biblioteca base"),
        shiny::strong(class = "filter-signal-value", paste(local_catalog_count, "tickers"))
      ),
      shiny::div(
        class = "filter-signal",
        shiny::span(class = "filter-signal-label", "Mercados visibles"),
        shiny::strong(class = "filter-signal-value", length(exchange_names))
      ),
      shiny::div(
        class = "filter-signal",
        shiny::span(class = "filter-signal-label", "Modo"),
        shiny::strong(class = "filter-signal-value", "Busqueda remota")
      )
    ),
    textInput(
      inputId = ns("search_query"),
      label = "Buscar empresa o ticker",
      placeholder = "Ej. Toyota, Ecopetrol, Cementos Argos, Sony, Allianz"
    ),
    shiny::div(
      class = "exchange-button-group",
      shiny::span(class = "exchange-button-label", "Seleccion guiada por mercado"),
      shiny::div(
        class = "exchange-button-row",
        actionButton(
          inputId = ns("select_all"),
          label = "Todas",
          class = "btn btn-outline-secondary btn-sm market-shortcut"
        ),
        actionButton(
          inputId = ns("clear_selection"),
          label = "Limpiar",
          class = "btn btn-outline-secondary btn-sm market-shortcut"
        ),
        lapply(exchange_names, function(exchange_name) {
          actionButton(
            inputId = ns(paste0("exchange_", slugify_exchange(exchange_name))),
            label = paste0(
              exchange_display_label(exchange_name),
              " (",
              length(exchange_groups[[exchange_name]] %||% character()),
              ")"
            ),
            class = "btn btn-outline-primary btn-sm market-shortcut"
          )
        })
      )
    ),
    selectizeInput(
      inputId = ns("symbols"),
      label = "Acciones",
      choices = choices,
      selected = selected,
      multiple = TRUE,
      options = list(
        placeholder = "Ej. AAPL, PFAVAL.CL, 7203.T, SAP.DE",
        persist = FALSE,
        create = base::I("function(input) { return { value: input, text: input }; }")
      )
    ),
    shiny::tags$small(
      class = "text-muted",
      "Sufijos utiles: .CL Colombia, .T Japon, .L Reino Unido, .TO Canada, .DE Alemania, .SA Brasil."
    )
  )
}

filters_server <- function(id, choices = NULL, exchange_groups = list(), search_fn = NULL) {
  moduleServer(id, function(input, output, session) {
    all_symbols <- unname(unlist(choices %||% character(), use.names = FALSE))
    current_choices <- reactiveVal(choices)
    search_query <- debounce(
      reactive(trimws(input$search_query %||% "")),
      millis = 400
    )

    update_symbol_choices <- function(new_choices, selected_symbols = isolate(input$symbols %||% character())) {
      current_choices(new_choices)
      updateSelectizeInput(
        session = session,
        inputId = "symbols",
        choices = new_choices,
        selected = selected_symbols,
        server = TRUE
      )
    }

    observeEvent(
      search_query(),
      {
        query <- search_query()

        if (!nzchar(query)) {
          message("[filters_module] Busqueda vacia: se restauran opciones base")
          update_symbol_choices(choices)
          return(invisible(NULL))
        }

        if (!is.function(search_fn)) {
          return(invisible(NULL))
        }

        message("[filters_module] Busqueda por nombre/ticker: ", query)
        search_results <- tryCatch(
          search_fn(query),
          error = function(error) {
            message("[filters_module] Search error: ", conditionMessage(error))
            NULL
          }
        )

        if (is.null(search_results) || !nrow(search_results)) {
          message("[filters_module] Sin resultados para la busqueda: ", query)
          return(invisible(NULL))
        }

        update_symbol_choices(as_grouped_choices(search_results))
      },
      ignoreInit = FALSE
    )

    observeEvent(
      input$select_all,
      {
        message("[filters_module] Seleccion rapida: todas las bolsas")
        updateTextInput(session = session, inputId = "search_query", value = "")
        update_symbol_choices(choices, selected_symbols = all_symbols)
      },
      ignoreInit = TRUE
    )

    observeEvent(
      input$clear_selection,
      {
        message("[filters_module] Seleccion rapida: limpiar")
        updateTextInput(session = session, inputId = "search_query", value = "")
        update_symbol_choices(choices, selected_symbols = character())
      },
      ignoreInit = TRUE
    )

    lapply(names(exchange_groups), function(exchange_name) {
      observeEvent(
        input[[paste0("exchange_", slugify_exchange(exchange_name))]],
        {
          selected_symbols <- exchange_groups[[exchange_name]] %||% character()
          message(
            "[filters_module] Seleccion rapida para bolsa ",
            exchange_name,
            ": ",
            paste(selected_symbols, collapse = ", ")
          )
          updateTextInput(session = session, inputId = "search_query", value = "")
          update_symbol_choices(choices, selected_symbols = selected_symbols)
        },
        ignoreInit = TRUE
      )
    })

    list(
      selected_symbols = reactive(input$symbols %||% character())
    )
  })
}

slugify_exchange <- function(value) {
  gsub("[^a-z0-9]+", "_", tolower(value))
}

ordered_exchange_names <- function(exchange_names) {
  preferred_order <- c("NASDAQ", "NYSE", "BVC", "TSE", "LSE", "TSX", "XETRA", "B3")
  preferred_order[preferred_order %in% exchange_names] |>
    c(sort(setdiff(exchange_names, preferred_order)))
}

exchange_display_label <- function(exchange_name) {
  labels <- c(
    NASDAQ = "NASDAQ · USA",
    NYSE = "NYSE · USA",
    BVC = "BVC · Colombia",
    TSE = "TSE · Japon",
    LSE = "LSE · Reino Unido",
    TSX = "TSX · Canada",
    XETRA = "XETRA · Alemania",
    B3 = "B3 · Brasil"
  )

  labels[[exchange_name]] %||% exchange_name
}

as_grouped_choices <- function(instrument_data) {
  split_data <- split(instrument_data, instrument_data$exchange)

  lapply(split_data, function(group_data) {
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
  })
}

`%||%` <- function(left, right) {
  if (is.null(left)) right else left
}
