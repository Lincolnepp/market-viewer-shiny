box::use(
  shiny[shinyApp],
  R/app/ui,
  R/app/server
)

shinyApp(
  ui = ui[["app_ui"]](),
  server = server[["app_server"]]
)
