box::use(
  shiny[NS, moduleServer, renderUI, uiOutput, tags],
  bslib[card, layout_column_wrap]
)

market_status_ui <- function(id) {
  ns <- NS(id)

  card(
    class = "dashboard-card section-card",
    full_screen = FALSE,
    shiny::h4("Reloj de bolsas"),
    uiOutput(ns("status_cards"))
  )
}

market_status_server <- function(id, status_data) {
  moduleServer(id, function(input, output, session) {
    output$status_cards <- renderUI({
      data <- status_data()

      if (is.null(data) || !nrow(data)) {
        return(shiny::p("Sin datos de estado de mercado todavia."))
      }

      cards <- lapply(seq_len(nrow(data)), function(index) {
        row <- data[index, , drop = FALSE]
        is_open <- identical(row$status, "Abierta")

        card(
          class = paste(
            "status-card",
            if (is_open) "status-card-open" else "status-card-closed"
          ),
          shiny::div(
            class = "status-card-top",
            shiny::h5(paste(row$symbol, "-", row$exchange)),
            shiny::span(
              class = paste(
                "status-pill",
                if (is_open) "status-pill-open" else "status-pill-closed"
              ),
              row$status
            )
          ),
          tags$p(class = "status-line", paste("Hora local:", row$local_time)),
          tags$p(class = "status-line", paste("Sesion:", row$session)),
          tags$p(class = "status-line", paste("Detalle:", row$details))
        )
      })

      do.call(layout_column_wrap, c(width = "320px", cards))
    })
  })
}
