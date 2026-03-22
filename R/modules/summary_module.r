box::use(
  shiny[NS, moduleServer, renderUI, uiOutput],
  bslib[card, layout_column_wrap],
  dplyr[arrange, desc]
)

summary_ui <- function(id) {
  ns <- NS(id)

  card(
    class = "dashboard-card section-card",
    full_screen = FALSE,
    shiny::h4("Radar de posiciones"),
    uiOutput(ns("summary_cards"))
  )
}

summary_server <- function(id, summary_data) {
  moduleServer(id, function(input, output, session) {
    output$summary_cards <- renderUI({
      data <- summary_data()

      if (is.null(data) || !nrow(data)) {
        return(shiny::p("Selecciona activos validos para ver metricas."))
      }

      cards <- lapply(seq_len(nrow(data)), function(index) {
        row <- data[index, , drop = FALSE]
        is_positive <- isTRUE(row$change_pct >= 0)

        card(
          class = paste(
            "metric-card",
            if (is_positive) "metric-card-positive" else "metric-card-negative"
          ),
          shiny::div(
            class = "metric-kicker",
            paste(row$symbol, "\u2022", row$exchange)
          ),
          shiny::div(
            class = "metric-price-row",
            shiny::div(
              class = "metric-price",
              paste(round(row$last_close, 2), row$currency)
            ),
            shiny::div(
              class = paste(
                "metric-badge",
                if (is_positive) "metric-badge-positive" else "metric-badge-negative"
              ),
              row$change_label
            )
          ),
          shiny::div(
            class = "metric-grid",
            shiny::div(
              class = "metric-stat",
              shiny::span(class = "metric-label", "Max 180d"),
              shiny::strong(round(row$high_180d, 2))
            ),
            shiny::div(
              class = "metric-stat",
              shiny::span(class = "metric-label", "Min 180d"),
              shiny::strong(round(row$low_180d, 2))
            ),
            shiny::div(
              class = "metric-stat",
              shiny::span(class = "metric-label", "Ultimo dato"),
              shiny::strong(as.character(row$last_date))
            )
          )
        )
      })

      do.call(layout_column_wrap, c(width = "320px", cards))
    })
  })
}
