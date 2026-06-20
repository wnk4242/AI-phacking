.script_file <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0) return(sub("^--file=", "", file_arg[1]))
  NULL
}
this_file <- .script_file()
viz_dir <- if (!is.null(this_file)) dirname(normalizePath(this_file)) else normalizePath(getwd())

if (!requireNamespace("shiny", quietly = TRUE)) {
  stop("Package 'shiny' is required. Install it with install.packages('shiny').")
}

port <- suppressWarnings(as.integer(Sys.getenv("PHACK_VIZ_PORT", unset = "3838")))
if (is.na(port)) port <- 3838L
shiny::runApp(viz_dir, host = "127.0.0.1", port = port, launch.browser = interactive())
