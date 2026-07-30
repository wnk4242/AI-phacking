app_dir <- normalizePath(
  file.path("shiny visualization", "3.0 (chatgpt empirical)"),
  mustWork = TRUE
)
shiny::runApp(
  appDir = app_dir,
  host = "127.0.0.1",
  port = 3838,
  launch.browser = FALSE
)
