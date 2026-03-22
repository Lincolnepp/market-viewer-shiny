box::use(
  shiny[NS, moduleServer, renderUI, uiOutput, validate, need],
  bslib[card],
  plotly[
    plotlyOutput, renderPlotly, plot_ly, add_lines, add_bars,
    layout, subplot, config
  ],
  dplyr[
    arrange, group_by, mutate, ungroup, first, last, slice_tail,
    summarise, n_distinct
  ],
  zoo[rollmean]
)

price_chart_ui <- function(id) {
  ns <- NS(id)

  card(
    class = "dashboard-card section-card chart-card",
    full_screen = TRUE,
    uiOutput(ns("chart_header")),
    plotlyOutput(ns("price_plot"), height = "560px"),
    uiOutput(ns("chart_stats"))
  )
}

price_chart_server <- function(id, prices_data) {
  moduleServer(id, function(input, output, session) {
    output$chart_header <- renderUI({
      prices <- prices_data()

      if (is.null(prices) || !nrow(prices)) {
        return(
          shiny::div(
            class = "chart-hero chart-hero-empty",
            shiny::div(
              class = "chart-hero-main",
              shiny::div(
                class = "chart-hero-copy",
                shiny::span(class = "chart-kicker", "Panel central"),
                shiny::h3(class = "chart-title", "Sin grafico activo"),
                shiny::p(
                  class = "chart-subcopy",
                  "Busca una empresa o elige un ticker para abrir el panel principal de mercado."
                )
              )
            ),
            shiny::div(
              class = "chart-chip-row",
              shiny::span(class = "chart-chip", "Refresh auto"),
              shiny::span(class = "chart-chip", "Bolsas globales"),
              shiny::span(class = "chart-chip", "Busqueda Yahoo")
            )
          )
        )
      }

      unique_symbols <- unique(prices$symbol)

      if (length(unique_symbols) == 1) {
        return(build_single_symbol_header(prices))
      }

      build_comparison_header(prices)
    })

    output$price_plot <- renderPlotly({
      prices <- prices_data()

      validate(
        need(!is.null(prices), "Todavia no hay datos para graficar."),
        need(nrow(prices) > 0, "No hay precios disponibles para los tickers seleccionados.")
      )

      unique_symbols <- unique(prices$symbol)

      if (length(unique_symbols) == 1) {
        return(build_single_symbol_plotly(prices))
      }

      build_comparison_plotly(prices)
    })

    output$chart_stats <- renderUI({
      prices <- prices_data()

      if (is.null(prices) || !nrow(prices)) {
        return(NULL)
      }

      unique_symbols <- unique(prices$symbol)

      if (length(unique_symbols) == 1) {
        return(build_single_symbol_stats(prices))
      }

      build_comparison_stats(prices)
    })
  })
}

build_single_symbol_header <- function(prices) {
  chart_data <- prices |>
    arrange(date)

  last_row <- chart_data[nrow(chart_data), , drop = FALSE]
  previous_adjusted <- if (nrow(chart_data) >= 2) chart_data$adjusted[[nrow(chart_data) - 1]] else last_row$adjusted[[1]]
  absolute_change <- last_row$adjusted[[1]] - previous_adjusted
  pct_change <- if (isTRUE(previous_adjusted > 0)) absolute_change / previous_adjusted else 0
  trend_positive <- isTRUE(absolute_change >= 0)

  shiny::div(
    class = "chart-hero",
    shiny::div(
      class = "chart-hero-main",
      shiny::div(
        class = "chart-avatar",
        substr(last_row$symbol[[1]], 1, 3)
      ),
      shiny::div(
        class = "chart-hero-copy",
        shiny::span(
          class = "chart-kicker",
          paste(last_row$symbol[[1]], "-", last_row$exchange[[1]])
        ),
        shiny::h3(
          class = "chart-title",
          paste(format_number(last_row$adjusted[[1]]), last_row$currency[[1]])
        ),
        shiny::p(
          class = paste(
            "chart-subcopy",
            if (trend_positive) "chart-subcopy-positive" else "chart-subcopy-negative"
          ),
          paste(
            if (trend_positive) "Sube" else "Cae",
            format_signed_value(absolute_change),
            last_row$currency[[1]],
            "(",
            format_signed_percent(pct_change),
            ") en la ultima rueda"
          )
        )
      )
    ),
    shiny::div(
      class = "chart-chip-row",
      shiny::span(class = "chart-chip chart-chip-accent", "Auto 30s"),
      shiny::span(class = "chart-chip", "Estado 2s"),
      shiny::span(class = "chart-chip", "Area + volumen"),
      shiny::span(class = "chart-chip", paste(nrow(chart_data), "cierres"))
    )
  )
}

build_comparison_header <- function(prices) {
  comparison_data <- prices |>
    arrange(symbol, date) |>
    group_by(symbol, exchange) |>
    summarise(
      first_close = first(adjusted),
      last_close = last(adjusted),
      .groups = "drop"
    ) |>
    mutate(
      perf = ifelse(first_close > 0, (last_close / first_close) - 1, NA_real_)
    ) |>
    arrange(desc(perf))

  leader <- comparison_data[1, , drop = FALSE]

  shiny::div(
    class = "chart-hero",
    shiny::div(
      class = "chart-hero-main",
      shiny::div(
        class = "chart-avatar chart-avatar-wide",
        paste(n_distinct(prices$exchange), "MK")
      ),
      shiny::div(
        class = "chart-hero-copy",
        shiny::span(class = "chart-kicker", "Comparador global"),
        shiny::h3(
          class = "chart-title",
          paste(
            n_distinct(prices$symbol),
            "activos en",
            n_distinct(prices$exchange),
            "bolsas"
          )
        ),
        shiny::p(
          class = "chart-subcopy chart-subcopy-positive",
          paste(
            "Mejor momentum:",
            leader$symbol[[1]],
            "(",
            format_signed_percent(leader$perf[[1]]),
            ")"
          )
        )
      )
    ),
    shiny::div(
      class = "chart-chip-row",
      shiny::span(class = "chart-chip chart-chip-accent", "Base 100"),
      shiny::span(class = "chart-chip", "Zoom"),
      shiny::span(class = "chart-chip", "Hover unificado"),
      shiny::span(class = "chart-chip", "Etiquetas finales")
    )
  )
}

build_single_symbol_stats <- function(prices) {
  chart_data <- prices |>
    arrange(date)

  last_row <- chart_data[nrow(chart_data), , drop = FALSE]

  shiny::div(
    class = "chart-stat-grid",
    chart_stat_card("Max 180d", format_number(max(chart_data$high, na.rm = TRUE))),
    chart_stat_card("Min 180d", format_number(min(chart_data$low, na.rm = TRUE))),
    chart_stat_card("Volumen", format_number(last_row$volume[[1]], digits = 0)),
    chart_stat_card("Ultimo corte", as.character(last_row$date[[1]]))
  )
}

build_comparison_stats <- function(prices) {
  performance <- prices |>
    arrange(symbol, date) |>
    group_by(symbol, exchange) |>
    summarise(
      first_close = first(adjusted),
      last_close = last(adjusted),
      last_date = last(date),
      .groups = "drop"
    ) |>
    mutate(
      perf = ifelse(first_close > 0, (last_close / first_close) - 1, NA_real_)
    ) |>
    arrange(desc(perf))

  leader <- performance[1, , drop = FALSE]
  laggard <- performance[nrow(performance), , drop = FALSE]

  shiny::div(
    class = "chart-stat-grid",
    chart_stat_card("Activos", n_distinct(prices$symbol)),
    chart_stat_card("Bolsas", n_distinct(prices$exchange)),
    chart_stat_card("Lider", paste(leader$symbol[[1]], format_signed_percent(leader$perf[[1]]))),
    chart_stat_card("Rezagado", paste(laggard$symbol[[1]], format_signed_percent(laggard$perf[[1]])))
  )
}

chart_stat_card <- function(label, value) {
  shiny::div(
    class = "chart-stat-card",
    shiny::span(class = "chart-stat-label", label),
    shiny::strong(class = "chart-stat-value", value)
  )
}

build_single_symbol_plotly <- function(prices) {
  chart_data <- prices |>
    arrange(date) |>
    mutate(
      trend_color = ifelse(adjusted >= first(adjusted), "#29c68d", "#f08c82"),
      volume_color = ifelse(close >= open, "#7be1bc", "#f6b0b7"),
      ma20 = rollmean(adjusted, 20, fill = NA, align = "right"),
      ma50 = rollmean(adjusted, 50, fill = NA, align = "right")
    )

  accent_color <- if (last(chart_data$adjusted) >= first(chart_data$adjusted)) "#29c68d" else "#f08c82"

  price_panel <- plot_ly(
    data = chart_data,
    x = ~date,
    y = ~adjusted,
    type = "scatter",
    mode = "lines",
    name = unique(chart_data$symbol)[[1]],
    line = list(color = accent_color, width = 3, shape = "spline"),
    fill = "tozeroy",
    fillcolor = rgba_color(accent_color, 0.12),
    hovertemplate = paste0(
      "<b>", unique(chart_data$symbol)[[1]], "</b><br>",
      "%{x|%Y-%m-%d}<br>",
      "Ajustado: %{y:.2f} ", unique(chart_data$currency)[[1]], "<br>",
      "Open: %{customdata[0]:.2f}<br>",
      "High: %{customdata[1]:.2f}<br>",
      "Low: %{customdata[2]:.2f}<br>",
      "Close: %{customdata[3]:.2f}<extra></extra>"
    ),
    customdata = as.matrix(chart_data[, c("open", "high", "low", "close")])
  ) |>
    add_lines(
      x = ~date,
      y = ~ma20,
      name = "MA 20",
      line = list(color = "#8a8df7", width = 1.3, dash = "dot"),
      hovertemplate = "MA 20: %{y:.2f}<extra></extra>"
    ) |>
    add_lines(
      x = ~date,
      y = ~ma50,
      name = "MA 50",
      line = list(color = "#f2a7c6", width = 1.3, dash = "dot"),
      hovertemplate = "MA 50: %{y:.2f}<extra></extra>"
    ) |>
    layout(
      yaxis = list(
        title = paste("Precio", unique(chart_data$currency)[[1]]),
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.14)",
        zeroline = FALSE,
        tickfont = list(color = "#93a8c0"),
        titlefont = list(color = "#c9d8e8")
      ),
      xaxis = list(
        title = "",
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.10)",
        rangeslider = list(visible = FALSE),
        rangeselector = range_selector_buttons(),
        tickfont = list(color = "#93a8c0")
      ),
      hovermode = "x unified",
      paper_bgcolor = "#0f1724",
      plot_bgcolor = "#0f1724",
      font = list(color = "#dce7f3"),
      legend = list(orientation = "h", y = 1.08, x = 0, font = list(color = "#dce7f3")),
      margin = list(l = 60, r = 24, t = 20, b = 20),
      hoverlabel = list(
        bgcolor = "#182433",
        bordercolor = "#2a3c53",
        font = list(color = "#f6fbff")
      )
    )

  volume_panel <- plot_ly(
    data = chart_data,
    x = ~date,
    y = ~volume,
    type = "bar",
    name = "Volumen",
    marker = list(color = chart_data$volume_color),
    hovertemplate = "Volumen: %{y:,}<extra></extra>",
    showlegend = FALSE
  ) |>
    layout(
      yaxis = list(
        title = "Volumen",
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.10)",
        tickfont = list(color = "#8ea2b9"),
        titlefont = list(color = "#c9d8e8")
      ),
      xaxis = list(
        title = "",
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.08)",
        rangeslider = list(visible = TRUE, bgcolor = "#13202f", bordercolor = "#2c3e52"),
        tickfont = list(color = "#8ea2b9")
      ),
      paper_bgcolor = "#0f1724",
      plot_bgcolor = "#0f1724",
      font = list(color = "#dce7f3"),
      margin = list(l = 60, r = 24, t = 10, b = 40)
    )

  subplot(
    price_panel,
    volume_panel,
    nrows = 2,
    shareX = TRUE,
    heights = c(0.76, 0.24),
    titleY = TRUE
  ) |>
    config(
      displaylogo = FALSE,
      modeBarButtonsToRemove = c("lasso2d", "select2d", "autoScale2d")
    )
}

build_comparison_plotly <- function(prices) {
  comparison_data <- prices |>
    arrange(symbol, date) |>
    group_by(symbol, exchange) |>
    mutate(
      base_price = first(adjusted),
      indexed_close = (adjusted / base_price) * 100
    ) |>
    ungroup()

  last_points <- comparison_data |>
    group_by(symbol, exchange) |>
    slice_tail(n = 1) |>
    ungroup()

  symbol_names <- unique(comparison_data$symbol)
  palette_values <- c(
    "#29c68d", "#8a8df7", "#f2a7c6", "#f4bf58",
    "#79b8ff", "#9be7c6", "#c7b8ff", "#f79d65"
  )

  if (length(symbol_names) > length(palette_values)) {
    palette_values <- grDevices::hcl.colors(length(symbol_names), palette = "Dynamic")
  } else {
    palette_values <- palette_values[seq_along(symbol_names)]
  }

  palette_map <- stats::setNames(palette_values, symbol_names)
  comparison_plot <- plot_ly()

  for (symbol_name in symbol_names) {
    symbol_data <- comparison_data[comparison_data$symbol == symbol_name, , drop = FALSE]

    comparison_plot <- comparison_plot |>
      add_lines(
        data = symbol_data,
        x = ~date,
        y = ~indexed_close,
        name = paste(symbol_name, unique(symbol_data$exchange)),
        line = list(color = unname(palette_map[[symbol_name]]), width = 2.4, shape = "spline"),
        hovertemplate = paste0(
          "<b>", symbol_name, "</b><br>",
          "%{x|%Y-%m-%d}<br>",
          "Base 100: %{y:.2f}<extra></extra>"
        )
      )
  }

  comparison_plot |>
    layout(
      xaxis = list(
        title = "",
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.12)",
        rangeslider = list(visible = TRUE),
        rangeselector = range_selector_buttons(),
        tickfont = list(color = "#93a8c0")
      ),
      yaxis = list(
        title = "Base 100",
        zeroline = FALSE,
        showgrid = TRUE,
        gridcolor = "rgba(177, 191, 209, 0.12)",
        tickfont = list(color = "#93a8c0"),
        titlefont = list(color = "#c9d8e8")
      ),
      hovermode = "x unified",
      paper_bgcolor = "#0f1724",
      plot_bgcolor = "#0f1724",
      font = list(color = "#dce7f3"),
      legend = list(orientation = "h", y = 1.08, x = 0, font = list(color = "#dce7f3")),
      margin = list(l = 60, r = 30, t = 20, b = 40),
      shapes = list(
        list(
          type = "line",
          x0 = min(comparison_data$date),
          x1 = max(comparison_data$date),
          y0 = 100,
          y1 = 100,
          line = list(color = "rgba(204, 215, 227, 0.35)", dash = "dash", width = 1)
        )
      ),
      annotations = lapply(seq_len(nrow(last_points)), function(index) {
        row <- last_points[index, , drop = FALSE]

        list(
          x = row$date[[1]],
          y = row$indexed_close[[1]],
          text = paste0(row$symbol[[1]], " ", sprintf("%.1f", row$indexed_close[[1]])),
          xanchor = "left",
          yanchor = "middle",
          xshift = 12,
          showarrow = FALSE,
          font = list(size = 11, color = palette_map[[row$symbol[[1]]]])
        )
      })
    ) |>
    config(
      displaylogo = FALSE,
      modeBarButtonsToRemove = c("lasso2d", "select2d", "autoScale2d")
    )
}

range_selector_buttons <- function() {
  list(
    buttons = list(
      list(count = 1, label = "1M", step = "month", stepmode = "backward"),
      list(count = 3, label = "3M", step = "month", stepmode = "backward"),
      list(count = 6, label = "6M", step = "month", stepmode = "backward"),
      list(step = "all", label = "Todo")
    ),
    x = 0,
    y = 1.13,
    bgcolor = "#f6f8fb",
    activecolor = "#dff9ef",
    bordercolor = "#2e4158",
    font = list(color = "#203246", size = 11)
  )
}

rgba_color <- function(hex, alpha = 1) {
  rgb_values <- grDevices::col2rgb(hex)
  sprintf(
    "rgba(%s, %s, %s, %s)",
    rgb_values[1, 1],
    rgb_values[2, 1],
    rgb_values[3, 1],
    alpha
  )
}

format_number <- function(value, digits = 2) {
  format(
    round(value, digits),
    big.mark = ",",
    scientific = FALSE,
    trim = TRUE,
    nsmall = digits
  )
}

format_signed_value <- function(value, digits = 2) {
  paste0(if (isTRUE(value >= 0)) "+" else "", format_number(value, digits))
}

format_signed_percent <- function(value, digits = 2) {
  paste0(if (isTRUE(value >= 0)) "+" else "", formatC(value * 100, format = "f", digits = digits), "%")
}
