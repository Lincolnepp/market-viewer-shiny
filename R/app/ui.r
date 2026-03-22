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

  fluidPage(
    theme = bs_theme(
      version = 5,
      bg = "#ffffff",
      fg = "#1f2a37",
      primary = "#38c793",
      secondary = "#f5f7fb",
      base_font = bslib::font_google("Manrope"),
      heading_font = bslib::font_google("Space Grotesk")
    ),
    tags$head(
      tags$style(shiny::HTML("
        body {
          background: #ffffff;
          color: #1f2a37;
        }
        .container-fluid {
          padding-left: 0;
          padding-right: 0;
        }
        .app-shell {
          display: grid;
          grid-template-columns: 96px minmax(0, 1fr);
          min-height: 100vh;
          position: relative;
          overflow: hidden;
        }
        .app-sidebar {
          background: linear-gradient(180deg, #f6fbf8 0%, #fbf8ff 100%);
          border-right: 1px solid #ebf0f4;
          padding: 22px 14px;
          display: flex;
          flex-direction: column;
          gap: 24px;
          align-items: center;
          position: sticky;
          top: 0;
          height: 100vh;
        }
        .brand-chip {
          width: 56px;
          height: 56px;
          border-radius: 18px;
          background: linear-gradient(135deg, #dff9ef 0%, #ede5ff 100%);
          display: flex;
          align-items: center;
          justify-content: center;
          color: #22b07d;
          font-size: 1.3rem;
          box-shadow: 0 16px 36px rgba(56, 199, 147, 0.14);
        }
        .sidebar-market {
          text-align: center;
        }
        .sidebar-market strong {
          display: block;
          font-size: 0.82rem;
          color: #22313f;
        }
        .sidebar-market span {
          display: block;
          font-size: 0.72rem;
          color: #7a8795;
        }
        .sidebar-nav {
          display: flex;
          flex-direction: column;
          gap: 10px;
          width: 100%;
        }
        .nav-item {
          display: flex;
          flex-direction: column;
          align-items: center;
          gap: 6px;
          padding: 12px 6px;
          border-radius: 18px;
          color: #6a7a88;
          background: transparent;
          border: 1px solid transparent;
          font-size: 0.74rem;
          font-weight: 700;
        }
        .nav-item i {
          font-size: 1rem;
        }
        .nav-item-active {
          color: #1b2a38;
          background: #ffffff;
          border-color: #e7eef6;
          box-shadow: 0 14px 34px rgba(46, 73, 102, 0.08);
        }
        .app-main {
          padding: 28px 32px 36px;
          position: relative;
        }
        .app-main::before,
        .app-main::after {
          content: '';
          position: absolute;
          border-radius: 999px;
          z-index: 0;
          pointer-events: none;
        }
        .app-main::before {
          width: 320px;
          height: 320px;
          top: -120px;
          right: -110px;
          background: radial-gradient(circle, rgba(138, 141, 247, 0.12) 0%, rgba(138, 141, 247, 0) 72%);
        }
        .app-main::after {
          width: 280px;
          height: 280px;
          bottom: -120px;
          left: -80px;
          background: radial-gradient(circle, rgba(56, 199, 147, 0.14) 0%, rgba(56, 199, 147, 0) 72%);
        }
        .app-main > * {
          position: relative;
          z-index: 1;
        }
        .hero-bar {
          display: flex;
          justify-content: space-between;
          gap: 24px;
          align-items: flex-start;
          margin-bottom: 22px;
        }
        .hero-copy {
          max-width: 700px;
        }
        .hero-kicker {
          display: inline-flex;
          align-items: center;
          gap: 10px;
          padding: 8px 14px;
          border-radius: 999px;
          background: #f7f3ff;
          color: #6b5fd2;
          font-size: 0.82rem;
          font-weight: 800;
          letter-spacing: 0.02em;
          text-transform: uppercase;
          margin-bottom: 14px;
        }
        .hero-copy h1 {
          font-size: clamp(2rem, 3vw, 3.1rem);
          margin-bottom: 0.6rem;
        }
        .hero-copy p {
          font-size: 1.02rem;
          color: #68788b;
          max-width: 720px;
          margin-bottom: 0;
        }
        .hero-metrics {
          display: flex;
          gap: 12px;
          flex-wrap: wrap;
          justify-content: flex-end;
        }
        .metric-pill {
          min-width: 220px;
          border-radius: 22px;
          padding: 14px 16px;
          border: 1px solid #ebf0f4;
          background: linear-gradient(180deg, #ffffff 0%, #f8fbff 100%);
          box-shadow: 0 18px 42px rgba(43, 63, 86, 0.08);
        }
        .metric-pill-label {
          display: block;
          color: #7b8796;
          font-size: 0.8rem;
          text-transform: uppercase;
          letter-spacing: 0.04em;
          margin-bottom: 4px;
        }
        .metric-pill-value {
          display: block;
          color: #1f2a37;
          font-size: 1rem;
          font-weight: 800;
        }
        .content-grid {
          display: grid;
          grid-template-columns: minmax(0, 1.55fr) minmax(320px, 0.95fr);
          gap: 22px;
          align-items: start;
        }
        .left-stack, .right-stack {
          display: flex;
          flex-direction: column;
          gap: 20px;
        }
        .dashboard-card {
          border: 1px solid #ebf0f4 !important;
          border-radius: 26px !important;
          background: linear-gradient(180deg, #ffffff 0%, #fbfcff 100%) !important;
          box-shadow: 0 18px 42px rgba(43, 63, 86, 0.08);
          overflow: hidden;
        }
        .section-card .card-body {
          padding: 1.35rem 1.35rem 1.25rem;
        }
        .section-card h4 {
          margin-bottom: 1rem;
          font-size: 1.05rem;
        }
        .chart-card .card-body {
          padding: 1.2rem 1.2rem 1.15rem;
        }
        .filter-card {
          background: linear-gradient(180deg, #fffefb 0%, #faf8ff 100%) !important;
        }
        .filter-signal-row {
          display: grid;
          grid-template-columns: repeat(3, minmax(0, 1fr));
          gap: 0.7rem;
          margin-bottom: 1rem;
        }
        .filter-signal {
          border-radius: 16px;
          border: 1px solid #e8eef5;
          background: rgba(255,255,255,0.8);
          padding: 0.8rem 0.85rem;
        }
        .filter-signal-label {
          display: block;
          font-size: 0.7rem;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          color: #8592a1;
          margin-bottom: 0.15rem;
        }
        .filter-signal-value {
          font-size: 0.96rem;
          color: #1f2a37;
        }
        .exchange-button-label {
          display: block;
          font-size: 0.75rem;
          font-weight: 800;
          color: #7b8796;
          margin-bottom: 0.6rem;
          text-transform: uppercase;
          letter-spacing: 0.05em;
        }
        .exchange-button-row {
          display: flex;
          flex-wrap: wrap;
          gap: 0.55rem;
          margin-bottom: 0.8rem;
        }
        .market-shortcut {
          border-radius: 999px !important;
          padding: 0.55rem 0.9rem !important;
          border: 1px solid #dfe8ef !important;
          background: #ffffff !important;
          color: #334155 !important;
          font-weight: 700 !important;
          box-shadow: none !important;
        }
        .market-shortcut:hover,
        .market-shortcut:focus {
          background: #f0fff8 !important;
          border-color: #38c793 !important;
          color: #1e7b64 !important;
        }
        .selectize-control.multi .selectize-input,
        .form-control {
          border-radius: 18px !important;
          border: 1px solid #dbe4ee !important;
          box-shadow: none !important;
          padding: 12px 14px !important;
        }
        .selectize-dropdown {
          border-radius: 18px !important;
          border: 1px solid #e7eef6 !important;
          box-shadow: 0 20px 40px rgba(32, 51, 74, 0.12) !important;
        }
        .metric-card, .status-card {
          border: 1px solid #edf2f7 !important;
          border-radius: 22px !important;
          box-shadow: none !important;
        }
        .metric-card-positive {
          background: linear-gradient(180deg, #fcfffd 0%, #f3fff9 100%) !important;
        }
        .metric-card-negative {
          background: linear-gradient(180deg, #fffefe 0%, #fff5f7 100%) !important;
        }
        .metric-kicker {
          font-size: 0.8rem;
          font-weight: 800;
          color: #7b8796;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          margin-bottom: 0.7rem;
        }
        .metric-price-row {
          display: flex;
          justify-content: space-between;
          gap: 12px;
          align-items: center;
          margin-bottom: 1rem;
        }
        .metric-price {
          font-size: 1.55rem;
          font-weight: 800;
          color: #1f2a37;
        }
        .metric-badge {
          display: inline-flex;
          align-items: center;
          border-radius: 999px;
          padding: 0.45rem 0.75rem;
          font-size: 0.78rem;
          font-weight: 800;
        }
        .metric-badge-positive {
          background: #e8fff5;
          color: #1f8b67;
        }
        .metric-badge-negative {
          background: #fff0f3;
          color: #d25b73;
        }
        .metric-grid {
          display: grid;
          grid-template-columns: repeat(3, minmax(0, 1fr));
          gap: 0.75rem;
        }
        .metric-stat {
          background: rgba(255,255,255,0.8);
          border-radius: 16px;
          padding: 0.8rem 0.85rem;
        }
        .metric-label {
          display: block;
          font-size: 0.72rem;
          color: #8b98a7;
          text-transform: uppercase;
          letter-spacing: 0.04em;
          margin-bottom: 0.25rem;
        }
        .chart-hero {
          display: flex;
          justify-content: space-between;
          gap: 18px;
          align-items: flex-start;
          margin-bottom: 0.9rem;
        }
        .chart-hero-main {
          display: flex;
          gap: 14px;
          align-items: center;
          min-width: 0;
        }
        .chart-avatar {
          min-width: 56px;
          height: 56px;
          padding: 0 0.8rem;
          border-radius: 18px;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          background: linear-gradient(135deg, #dcfaed 0%, #ece7ff 100%);
          color: #1f2a37;
          font-weight: 800;
          letter-spacing: 0.04em;
          box-shadow: 0 10px 30px rgba(56, 199, 147, 0.12);
        }
        .chart-avatar-wide {
          min-width: 72px;
        }
        .chart-hero-copy {
          min-width: 0;
        }
        .chart-kicker {
          display: inline-flex;
          align-items: center;
          gap: 8px;
          font-size: 0.78rem;
          font-weight: 800;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          color: #7a8795;
          margin-bottom: 0.32rem;
        }
        .chart-title {
          margin: 0;
          font-size: clamp(1.4rem, 2.2vw, 2.1rem);
          line-height: 1.05;
          color: #17212b;
        }
        .chart-subcopy {
          margin: 0.32rem 0 0;
          color: #6b7b8e;
          font-size: 0.94rem;
        }
        .chart-subcopy-positive {
          color: #179267;
        }
        .chart-subcopy-negative {
          color: #d56b7d;
        }
        .chart-hero-empty .chart-title {
          font-size: 1.4rem;
        }
        .chart-chip-row {
          display: flex;
          flex-wrap: wrap;
          gap: 0.55rem;
          justify-content: flex-end;
        }
        .chart-chip {
          display: inline-flex;
          align-items: center;
          padding: 0.48rem 0.72rem;
          border-radius: 999px;
          border: 1px solid #dce5ee;
          background: #ffffff;
          color: #536274;
          font-size: 0.75rem;
          font-weight: 800;
          letter-spacing: 0.01em;
        }
        .chart-chip-accent {
          background: #ddfbef;
          border-color: #bdeed9;
          color: #1a8663;
        }
        .chart-stat-grid {
          display: grid;
          grid-template-columns: repeat(4, minmax(0, 1fr));
          gap: 0.8rem;
          margin-top: 0.95rem;
        }
        .chart-stat-card {
          border-radius: 18px;
          border: 1px solid #e9eff6;
          background: linear-gradient(180deg, #ffffff 0%, #f8fbff 100%);
          padding: 0.9rem 1rem;
        }
        .chart-stat-label {
          display: block;
          font-size: 0.72rem;
          color: #8b98a7;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          margin-bottom: 0.24rem;
        }
        .chart-stat-value {
          color: #1f2a37;
          font-size: 0.96rem;
        }
        .status-card-open {
          background: linear-gradient(180deg, #fbfffd 0%, #f2fff8 100%) !important;
        }
        .status-card-closed {
          background: linear-gradient(180deg, #fffdfb 0%, #fff8f2 100%) !important;
        }
        .status-card-top {
          display: flex;
          justify-content: space-between;
          gap: 12px;
          align-items: center;
          margin-bottom: 0.85rem;
        }
        .status-pill {
          display: inline-flex;
          align-items: center;
          border-radius: 999px;
          padding: 0.35rem 0.7rem;
          font-size: 0.75rem;
          font-weight: 800;
        }
        .status-pill-open {
          background: #e8fff5;
          color: #168161;
        }
        .status-pill-closed {
          background: #fff1e8;
          color: #c9702a;
        }
        .status-line {
          margin-bottom: 0.35rem;
          color: #66788b;
        }
        .banner-shell {
          display: flex;
          flex-direction: column;
          gap: 10px;
        }
        .banner-shell strong {
          font-size: 0.82rem;
          text-transform: uppercase;
          letter-spacing: 0.05em;
          color: #7b8796;
        }
        .banner-shell p, .banner-shell ul {
          margin-bottom: 0;
        }
        @media (max-width: 1180px) {
          .content-grid {
            grid-template-columns: 1fr;
          }
          .chart-hero {
            flex-direction: column;
          }
          .chart-chip-row {
            justify-content: flex-start;
          }
        }
        @media (max-width: 880px) {
          .app-shell {
            grid-template-columns: 1fr;
          }
          .app-sidebar {
            height: auto;
            flex-direction: row;
            justify-content: space-between;
            align-items: center;
            padding: 16px 18px;
          }
          .sidebar-nav {
            flex-direction: row;
            justify-content: flex-end;
            flex-wrap: wrap;
          }
          .hero-bar {
            flex-direction: column;
          }
          .hero-metrics {
            width: 100%;
            justify-content: flex-start;
          }
          .filter-signal-row,
          .chart-stat-grid,
          .metric-grid {
            grid-template-columns: 1fr 1fr;
          }
        }
        @media (max-width: 620px) {
          .filter-signal-row,
          .chart-stat-grid,
          .metric-grid {
            grid-template-columns: 1fr;
          }
        }
      "))
    ),
    shiny::div(
      class = "app-shell",
      shiny::div(
        class = "app-sidebar",
        shiny::div(class = "brand-chip", icon("chart-line")),
        shiny::div(
          class = "sidebar-market",
          shiny::strong("Radar"),
          shiny::span("Mercados globales")
        ),
        shiny::div(
          class = "sidebar-nav",
          shiny::div(class = "nav-item nav-item-active", icon("compass"), "Inicio"),
          shiny::div(class = "nav-item", icon("search"), "Explorar"),
          shiny::div(class = "nav-item", icon("globe"), "Bolsas"),
          shiny::div(class = "nav-item", icon("briefcase"), "Portafolio")
        )
      ),
      shiny::div(
        class = "app-main",
        shiny::div(
          class = "hero-bar",
          shiny::div(
            class = "hero-copy",
            shiny::div(class = "hero-kicker", icon("bolt"), "Market Canvas"),
            shiny::h1("Un dashboard bursatil mas amplio, mas visual y mas util."),
            shiny::p("Busca acciones globales por nombre o ticker, explora mercados como Colombia y Japon con mas profundidad, y sigue el pulso de cada bolsa desde un panel pastel con lenguaje de trading desk.")
          ),
          shiny::div(
            class = "hero-metrics",
            shiny::div(
              class = "metric-pill",
              shiny::span(class = "metric-pill-label", "Ultima actualizacion"),
              shiny::span(class = "metric-pill-value", textOutput("last_updated", inline = TRUE))
            ),
            uiOutput("market_pulse")
          )
        ),
        shiny::div(
          class = "content-grid",
          shiny::div(
            class = "left-stack",
            price_chart_module$price_chart_ui("price_chart"),
            summary_module$summary_ui("summary")
          ),
          shiny::div(
            class = "right-stack",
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
