app_dir <- normalizePath(
  file.path("shiny visualization", "3.4 (chatgpt empirical)"),
  mustWork = TRUE
)
shiny::runApp(
  appDir = app_dir,
  host = "127.0.0.1",
  port = 3840,
  launch.browser = FALSE
)
