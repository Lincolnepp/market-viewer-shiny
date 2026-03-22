box::use(
  R6[R6Class],
  shiny[reactiveVal]
)

AppState <- R6Class(
  "AppState",
  public = list(
    selected_symbols = NULL,
    prices = NULL,
    summary = NULL,
    statuses = NULL,
    last_updated = NULL,
    errors = NULL,

    initialize = function(default_symbols = character()) {
      self$selected_symbols <- reactiveVal(default_symbols)
      self$prices <- reactiveVal(NULL)
      self$summary <- reactiveVal(NULL)
      self$statuses <- reactiveVal(NULL)
      self$last_updated <- reactiveVal(NULL)
      self$errors <- reactiveVal(NULL)
      message(
        "[AppState] Initialized selected_symbols with: ",
        paste(default_symbols, collapse = ", ")
      )
    },

    set_selected_symbols = function(value) {
      message("[AppState] selected_symbols updated: ", paste(value, collapse = ", "))
      self$selected_symbols(value)
    },

    set_prices = function(value) {
      rows <- if (is.null(value)) "NULL" else nrow(value)
      message("[AppState] prices updated. Rows: ", rows)
      self$prices(value)
    },

    set_summary = function(value) {
      rows <- if (is.null(value)) "NULL" else nrow(value)
      message("[AppState] summary updated. Rows: ", rows)
      self$summary(value)
    },

    set_statuses = function(value) {
      rows <- if (is.null(value)) "NULL" else nrow(value)
      message("[AppState] statuses updated. Rows: ", rows)
      self$statuses(value)
    },

    set_last_updated = function(value) {
      message("[AppState] last_updated set to: ", if (is.null(value)) "NULL" else as.character(value))
      self$last_updated(value)
    },

    set_errors = function(value) {
      rows <- if (is.null(value)) "NULL" else nrow(value)
      message("[AppState] errors updated. Rows: ", rows)
      self$errors(value)
    }
  )
)
