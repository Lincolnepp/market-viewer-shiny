box::use(
  lubridate[with_tz, ymd_hm],
  scales[label_percent]
)

format_timestamp <- function(value, timezone = "UTC") {
  if (is.null(value) || is.na(value)) {
    return("Sin actualizacion")
  }

  local_value <- with_tz(value, tzone = timezone)
  format(local_value, "%Y-%m-%d %H:%M:%S %Z")
}

parse_time_on_date <- function(date_value, time_value, timezone) {
  ymd_hm(
    paste(date_value, time_value),
    tz = timezone
  )
}

format_percent <- function(value) {
  label_percent(accuracy = 0.01)(value)
}
