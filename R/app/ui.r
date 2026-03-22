box::use(
  shiny[fluidPage, textOutput, uiOutput, tags, icon],
  bslib[bs_theme],
  ../utils/constants,
  ../modules/filters_module,
  ../modules/summary_module,
  ../modules/price_chart_module,
  ../modules/market_status_module
)

app_ui <- function() {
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

  curated_count <- nrow(instrument_data)
  exchange_count <- length(exchange_groups)

  fluidPage(
    theme = bs_theme(
      version = 5,
      bg = "#f7f9fc",
      fg = "#13212f",
      primary = "#185f58",
      secondary = "#e8edf4",
      base_font = bslib::font_google("Plus Jakarta Sans"),
      heading_font = bslib::font_google("Sora")
    ),
    tags$head(
      tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
      tags$link(rel = "stylesheet", type = "text/css", href = "custom.css")
    ),
    shiny::div(
      class = "app-shell",
      tags$aside(
        class = "app-sidebar",
        shiny::div(
          class = "brand-block",
          shiny::div(class = "brand-mark", icon("chart-line")),
          shiny::div(
            class = "brand-copy",
            shiny::span(class = "brand-title", "Market Viewer"),
            shiny::span(class = "brand-subtitle", "Shiny portfolio app")
          )
        ),
        shiny::div(
          class = "sidebar-market",
          shiny::span(class = "sidebar-market-label", "Cobertura actual"),
          shiny::strong(class = "sidebar-market-value", paste(exchange_count, "bolsas")),
          shiny::span(class = "sidebar-market-meta", paste(curated_count, "tickers curados"))
        ),
        shiny::div(
          class = "sidebar-nav",
          shiny::div(class = "nav-item nav-item-active", icon("compass"), "Dashboard"),
          shiny::div(class = "nav-item", icon("search"), "Explorar"),
          shiny::div(class = "nav-item", icon("globe"), "Mercados"),
          shiny::div(class = "nav-item", icon("chart-line"), "Serie"),
          shiny::div(class = "nav-item", icon("briefcase"), "Portafolio")
        ),
        shiny::div(
          class = "sidebar-footprint",
          shiny::span(class = "sidebar-footprint-label", "Stack"),
          shiny::div(
            class = "sidebar-chip-row",
            shiny::span(class = "sidebar-chip", "R"),
            shiny::span(class = "sidebar-chip", "Shiny"),
            shiny::span(class = "sidebar-chip", "box"),
            shiny::span(class = "sidebar-chip", "R6")
          )
        )
      ),
      tags$main(
        class = "app-main",
        tags$section(
          class = "hero-surface",
          shiny::div(
            class = "hero-grid",
            shiny::div(
            class = "hero-copy",
              shiny::div(class = "hero-kicker", icon("bolt"), "Portfolio Dashboard"),
              shiny::h1("Exploracion bursatil con presencia de producto real."),
              shiny::p("Un tablero premium para comparar acciones globales, monitorear sesiones de mercado y mostrar visuales listos para portafolio en GitHub, manteniendo la arquitectura modular en box y R6."),
              shiny::div(
                class = "hero-chip-row",
                shiny::span(class = "hero-chip hero-chip-accent", paste(curated_count, "tickers")),
                shiny::span(class = "hero-chip", paste(exchange_count, "bolsas conectadas")),
                shiny::span(class = "hero-chip", "Busqueda por nombre"),
                shiny::span(class = "hero-chip", "Auto refresh")
              )
            ),
            shiny::div(
              class = "hero-metrics",
              shiny::div(
                class = "metric-pill",
                shiny::span(class = "metric-pill-label", "Ultima actualizacion"),
                shiny::span(class = "metric-pill-value", textOutput("last_updated", inline = TRUE))
              ),
              uiOutput("market_pulse"),
              shiny::div(
                class = "metric-pill metric-pill-secondary",
                shiny::span(class = "metric-pill-label", "Cobertura"),
                shiny::span(class = "metric-pill-value", paste(curated_count, "tickers /", exchange_count, "bolsas"))
              )
            )
          )
        ),
        tags$section(
          class = "workspace-grid",
          shiny::div(
            class = "workspace-main",
            price_chart_module$price_chart_ui("price_chart"),
            summary_module$summary_ui("summary")
          ),
          shiny::div(
            class = "workspace-side",
            filters_module$filters_ui(
              "filters",
              choices = instrument_choices,
              selected = character(),
              exchange_groups = exchange_groups
            ),
            uiOutput("error_banner"),
            market_status_module$market_status_ui("market_status")
          )
        )
      )
    )
  )
}
