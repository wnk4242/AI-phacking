app_dir <- normalizePath(
  file.path("shiny visualization", "3.6 (chatgpt empirical)"),
  mustWork = TRUE
)
shiny::runApp(
  appDir = app_dir,
  host = "127.0.0.1",
  port = 3860,
  launch.browser = FALSE
)
