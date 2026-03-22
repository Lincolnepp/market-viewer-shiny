box::use(
  R6[R6Class],
  dplyr[filter, mutate, bind_rows],
  tibble[tibble],
  lubridate[with_tz, wday, dst],
  timeDate[holidayNYSE, holidayLONDON, holidayTSX],
  ../utils/time_utils
)

`%||%` <- function(left, right) {
  if (is.null(left) || !length(left) || (length(left) == 1 && is.na(left))) {
    right
  } else {
    left
  }
}

ExchangeStatusService <- R6Class(
  "ExchangeStatusService",
  public = list(
    exchange_catalog = NULL,

    initialize = function(exchange_catalog) {
      self$exchange_catalog <- exchange_catalog
    },

    build_status_table = function(instruments, as_of = Sys.time()) {
      if (!nrow(instruments)) {
        return(tibble())
      }

      rows <- lapply(seq_len(nrow(instruments)), function(index) {
        instrument <- instruments[index, , drop = FALSE]
        exchange_row <- self$exchange_catalog |>
          filter(exchange == instrument$exchange)

        if (!nrow(exchange_row)) {
          return(tibble(
            symbol = instrument$symbol,
            exchange = instrument$exchange,
            timezone = instrument$timezone %||% "UTC",
            local_time = time_utils$format_timestamp(as_of, instrument$timezone %||% "UTC"),
            session = "Desconocida",
            is_business_day = NA,
            status = "Sin soporte",
            details = "No hay configuracion local para esta bolsa."
          ))
        }

        timezone <- exchange_row$timezone[[1]]
        local_time <- with_tz(as_of, tzone = timezone)
        local_date <- as.Date(local_time)
        holiday_info <- private$get_holidays(exchange_row$holiday_calendar[[1]], local_date)
        holiday_dates <- holiday_info$dates
        session_details <- private$resolve_session(exchange_row, as_of, local_date)
        is_weekday <- wday(local_time, week_start = 1) <= 5
        is_holiday <- local_date %in% holiday_dates
        open_at <- time_utils$parse_time_on_date(local_date, session_details$open_time, timezone)
        close_at <- time_utils$parse_time_on_date(local_date, session_details$close_time, timezone)
        has_break <- !is.na(session_details$break_start) && !is.na(session_details$break_end)
        break_start_at <- if (has_break) {
          time_utils$parse_time_on_date(local_date, session_details$break_start, timezone)
        } else {
          NA
        }
        break_end_at <- if (has_break) {
          time_utils$parse_time_on_date(local_date, session_details$break_end, timezone)
        } else {
          NA
        }
        in_break <- has_break && local_time > break_start_at && local_time < break_end_at
        is_open <- is_weekday && !is_holiday && !in_break &&
          (
            (!has_break && local_time >= open_at && local_time <= close_at) ||
              (has_break && (
                (local_time >= open_at && local_time <= break_start_at) ||
                  (local_time >= break_end_at && local_time <= close_at)
              ))
          )
        session <- session_details$session_label
        details <- if (is_holiday) {
          "Festivo bursatil"
        } else if (!is_weekday) {
          "Fuera de dia habil"
        } else if (in_break) {
          "Pausa intermedia"
        } else {
          session_details$details
        }

        tibble(
          symbol = instrument$symbol,
          exchange = instrument$exchange,
          timezone = timezone,
          local_time = format(local_time, "%Y-%m-%d %H:%M %Z"),
          session = session,
          is_business_day = is_weekday && !is_holiday,
          status = if (is_open) "Abierta" else "Cerrada",
          details = details
        )
      })

      bind_rows(rows)
    }
  ),
  private = list(
    resolve_session = function(exchange_row, as_of, local_date) {
      open_time <- exchange_row$open_time[[1]]
      close_time <- exchange_row$close_time[[1]]
      break_start <- exchange_row$break_start[[1]]
      break_end <- exchange_row$break_end[[1]]
      details <- "Horario regular"

      if (!is.na(exchange_row$dst_reference_timezone[[1]]) &&
          !is.na(exchange_row$open_time_dst[[1]]) &&
          !is.na(exchange_row$close_time_dst[[1]])) {
        reference_time <- with_tz(as_of, tzone = exchange_row$dst_reference_timezone[[1]])

        if (isTRUE(dst(reference_time))) {
          open_time <- exchange_row$open_time_dst[[1]]
          close_time <- exchange_row$close_time_dst[[1]]
          details <- "Horario sincronizado con mercado de referencia"
        }
      }

      session_label <- if (!is.na(break_start) && !is.na(break_end)) {
        paste(open_time, "-", break_start, "/", break_end, "-", close_time)
      } else {
        paste(open_time, "-", close_time)
      }

      list(
        open_time = open_time,
        close_time = close_time,
        break_start = break_start,
        break_end = break_end,
        session_label = session_label,
        details = details
      )
    },

    get_holidays = function(calendar_name, date_value) {
      year_value <- as.integer(format(date_value, "%Y"))

      dates <- switch(
        calendar_name,
        "NYSE" = as.Date(holidayNYSE(year_value)),
        "LONDON" = as.Date(holidayLONDON(year_value)),
        "TSX" = as.Date(holidayTSX(year_value)),
        "XETRA_MANUAL" = private$xetra_holidays(year_value),
        "B3_MANUAL" = private$b3_holidays(year_value),
        "COLOMBIA_MANUAL" = private$colombia_holidays(year_value),
        "JPX_MANUAL" = private$jpx_holidays(year_value),
        as.Date(character())
      )

      list(
        dates = dates
      )
    },

    xetra_holidays = function(year_value) {
      as.Date(c(
        sprintf("%s-01-01", year_value),
        sprintf("%s-04-03", year_value),
        sprintf("%s-04-06", year_value),
        sprintf("%s-05-01", year_value),
        sprintf("%s-12-24", year_value),
        sprintf("%s-12-25", year_value),
        sprintf("%s-12-26", year_value),
        sprintf("%s-12-31", year_value)
      ))
    },

    b3_holidays = function(year_value) {
      as.Date(c(
        sprintf("%s-01-01", year_value),
        sprintf("%s-01-25", year_value),
        sprintf("%s-02-16", year_value),
        sprintf("%s-02-17", year_value),
        sprintf("%s-04-03", year_value),
        sprintf("%s-04-21", year_value),
        sprintf("%s-05-01", year_value),
        sprintf("%s-09-07", year_value),
        sprintf("%s-10-12", year_value),
        sprintf("%s-11-02", year_value),
        sprintf("%s-11-15", year_value),
        sprintf("%s-11-20", year_value),
        sprintf("%s-12-24", year_value),
        sprintf("%s-12-25", year_value),
        sprintf("%s-12-31", year_value)
      ))
    },

    colombia_holidays = function(year_value) {
      easter_sunday <- private$easter_date(year_value)

      sort(unique(as.Date(c(
        sprintf("%s-01-01", year_value),
        private$next_monday(as.Date(sprintf("%s-01-06", year_value))),
        private$next_monday(as.Date(sprintf("%s-03-19", year_value))),
        easter_sunday - 3,
        easter_sunday - 2,
        sprintf("%s-05-01", year_value),
        private$next_monday(easter_sunday + 39),
        private$next_monday(easter_sunday + 60),
        private$next_monday(easter_sunday + 68),
        private$next_monday(as.Date(sprintf("%s-06-29", year_value))),
        sprintf("%s-07-20", year_value),
        sprintf("%s-08-07", year_value),
        private$next_monday(as.Date(sprintf("%s-08-15", year_value))),
        private$next_monday(as.Date(sprintf("%s-10-12", year_value))),
        private$next_monday(as.Date(sprintf("%s-11-01", year_value))),
        private$next_monday(as.Date(sprintf("%s-11-11", year_value))),
        sprintf("%s-12-08", year_value),
        sprintf("%s-12-25", year_value)
      ))))
    },

    jpx_holidays = function(year_value) {
      holiday_map <- list(
        `2026` = as.Date(c(
          "2026-01-01", "2026-01-02", "2026-01-12", "2026-02-11", "2026-02-23",
          "2026-03-20", "2026-04-29", "2026-05-04", "2026-05-05", "2026-05-06",
          "2026-07-20", "2026-08-11", "2026-09-21", "2026-09-22", "2026-09-23",
          "2026-10-12", "2026-11-03", "2026-11-23", "2026-12-31"
        ))
      )

      holiday_map[[as.character(year_value)]] %||% as.Date(character())
    },

    next_monday = function(date_value) {
      weekday <- wday(date_value, week_start = 1)
      date_value + if (weekday == 1) 0 else (8 - weekday)
    },

    easter_date = function(year_value) {
      a <- year_value %% 19
      b <- year_value %/% 100
      c <- year_value %% 100
      d <- b %/% 4
      e <- b %% 4
      f <- (b + 8) %/% 25
      g <- (b - f + 1) %/% 3
      h <- (19 * a + b - d - g + 15) %% 30
      i <- c %/% 4
      k <- c %% 4
      l <- (32 + 2 * e + 2 * i - h - k) %% 7
      m <- (a + 11 * h + 22 * l) %/% 451
      month_value <- (h + l - 7 * m + 114) %/% 31
      day_value <- ((h + l - 7 * m + 114) %% 31) + 1
      as.Date(sprintf("%04d-%02d-%02d", year_value, month_value, day_value))
    }
  )
)
