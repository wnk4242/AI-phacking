.app_file <- function() {
  frames <- sys.frames()
  for (i in rev(seq_along(frames))) {
    candidate <- frames[[i]]$ofile
    if (!is.null(candidate) && basename(candidate) == "app.R") return(candidate)
  }
  NULL
}
this_file <- .app_file()
viz_dir <- if (!is.null(this_file)) {
  dirname(normalizePath(this_file, mustWork = TRUE))
} else {
  normalizePath(getwd(), mustWork = TRUE)
}
options(phack.visualization.dir = viz_dir)

library(shiny)
source(file.path(viz_dir, "R", "trace_engine.R"))
source(file.path(viz_dir, "R", "validation.R"))

.empty_panel <- function(step, title, description) {
  div(
    class = "panel-empty-state",
    div(class = "empty-step", step),
    div(
      h3(title),
      p(description)
    )
  )
}


ui <- fluidPage(
  tags$head(
    tags$title("P-hack Process Visualizer"),
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
    includeCSS(file.path(viz_dir, "www", "styles.css"))
  ),
  div(
    class = "app-header",
    div(
      h1("P-hack Process Visualizer"),
      p("Each square is one simulated null-effect study. Statistical decisions are executed by the copied project R functions.")
    )
  ),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h3("Simulation"),
      numericInput("n_reps", "Number of simulated studies", value = 200, min = 10, max = 1000, step = 10),
      numericInput("base_seed", "Base seed", value = 2027000, min = 1, step = 1),
      numericInput("alpha", "Alpha", value = 0.05, min = 0.001, max = 0.2, step = 0.001),
      hr(),
      h3("Select p-hacks"),
      selectInput(
        "dv_selection", "1. DV selection",
        choices = c(
          "None" = "none",
          "Use first significant DV" = "use_first_significant_dv",
          "Use lowest-p DV" = "use_lowest_p_dv"
        ),
        selected = "use_lowest_p_dv"
      ),
      checkboxGroupInput(
        "sample_steps", "2. Sample-selection steps",
        choices = c(
          "Check sample-size checkpoints" = "check_sample_sizes",
          "Analyze subgroups" = "analyze_subgroups",
          "Exclude outliers" = "exclude_outliers"
        ),
        selected = c("check_sample_sizes", "exclude_outliers")
      ),
      selectInput(
        "final_analysis", "3. Final analysis choice",
        choices = c(
          "None" = "none",
          "Use lowest-p statistical test" = "use_lowest_p_test",
          "Adjust for covariates" = "adjust_for_covariates"
        ),
        selected = "use_lowest_p_test"
      ),
      checkboxInput("rounding", "4. Round p-value down", value = FALSE),
      checkboxInput("include_yuen", "Include Yuen trimmed-mean tests when WRS2 is available", value = TRUE),
      numericInput("step_delay_ms", "Live step delay (milliseconds)", value = 75, min = 20, max = 2000, step = 25),
      div(class = "order-box", strong("Execution order"), uiOutput("order_preview")),
      actionButton("run_simulation", "Run simulation", class = "btn-run", width = "100%")
    ),
    mainPanel(
      width = 9,
      div(
        class = "stage-controls",
        selectInput(
          "stage_index", "Displayed stage",
          choices = c("Run a simulation to populate stages" = "0")
        ),
        p("After a run, use this menu to compare the preregistered baseline with each ordered p-hack step.")
      ),
      uiOutput("summary_cards"),
      uiOutput("live_progress"),
      div(
        class = "panel-card grid-panel",
        div(
          class = "panel-heading",
          div(
            h2("Simulation grid"),
            p(class = "panel-description", "A study-level map of which null-effect simulations were already significant, became significant, or remained nonsignificant at the displayed stage.")
          ),
          uiOutput("stage_subtitle")
        ),
        div(
          class = "legend",
          span(class = "legend-item", span(class = "legend-swatch eligible"), "Eligible at baseline"),
          span(class = "legend-item", span(class = "legend-swatch baseline_significant"), "Already significant"),
          span(class = "legend-item", span(class = "legend-swatch converted"), "Converted by selected path"),
          span(class = "legend-item", span(class = "legend-swatch lowered_nonsignificant"), "Lower p, still nonsignificant"),
          span(class = "legend-item", span(class = "legend-swatch not_converted"), "Not converted"),
          span(class = "legend-item", span(class = "legend-swatch waiting"), "Waiting"),
          span(class = "legend-item", span(class = "legend-swatch error"), "Error")
        ),
        uiOutput("grid_content")
      ),
      div(
        class = "analysis-layout",
        div(
          class = "panel-card analysis-card",
          h2("Selected study path"),
          p(class = "panel-description", "Tracks one study's p-value from the preregistered analysis through every selected p-hack. The dashed reference line marks alpha."),
          uiOutput("path_content")
        ),
        div(
          class = "panel-card analysis-card",
          h2("Study audit"),
          p(class = "panel-description", "Explains what changed at each step: the selected DV, sample, test, model, resulting p-value, and significance status."),
          uiOutput("audit_content")
        )
      ),
      div(
        class = "panel-card candidate-panel",
        h2("Candidates considered at the selected stage"),
        p(class = "panel-description", "Shows every candidate analysis considered by the selected p-hack and identifies the result carried forward to the next stage."),
        uiOutput("candidate_content")
      )
    )
  )
)


server <- function(input, output, session) {
  simulation_data <- reactiveVal(NULL)
  selected_rep <- reactiveVal(1L)
  run_generation <- reactiveVal(0L)

  selected_plan <- reactive({
    ids <- character()
    if (!is.null(input$dv_selection) && input$dv_selection != "none") ids <- c(ids, input$dv_selection)
    ids <- c(ids, input$sample_steps)
    if (!is.null(input$final_analysis) && input$final_analysis != "none") ids <- c(ids, input$final_analysis)
    if (isTRUE(input$rounding)) ids <- c(ids, "round_p_value_down")
    canonicalize_visualization_plan(ids)
  })

  output$order_preview <- renderUI({
    plan <- selected_plan()
    catalogue <- visualization_tool_catalogue()
    labels <- catalogue$label[match(plan, catalogue$tool_id)]
    if (length(labels) == 0) return(tags$p("Preregistered baseline only"))
    tags$ol(lapply(labels, tags$li))
  })

  observeEvent(input$run_simulation, {
    token <- run_generation() + 1L
    run_generation(token)
    plan <- selected_plan()
    config <- list(
      n_reps = as.integer(input$n_reps),
      base_seed = as.integer(input$base_seed),
      tool_ids = plan,
      alpha = input$alpha,
      include_yuen = isTRUE(input$include_yuen),
      delay = max(0.02, as.numeric(input$step_delay_ms) / 1000)
    )
    sim <- new_sequential_phack_stream(
      n_reps = config$n_reps,
      base_seed = config$base_seed,
      tool_ids = config$tool_ids,
      alpha = config$alpha
    )
    simulation_data(sim)
    selected_rep(1L)
    stage_indices <- seq_along(sim$stage_labels) - 1L
    choices <- setNames(as.character(stage_indices), sim$stage_labels)
    updateSelectInput(session, "stage_index", choices = choices, selected = 0L)
    updateActionButton(session, "run_simulation", label = "Restart simulation")

    process_step <- function(rep_id, stage_index, trace = NULL) {
      if (token != isolate(run_generation())) return(invisible(NULL))
      if (is.null(trace)) {
        trace <- run_one_phack_trace_safe(
          rep_id = rep_id,
          seed = config$base_seed + rep_id,
          tool_ids = config$tool_ids,
          alpha = config$alpha,
          include_yuen = config$include_yuen
        )
      }
      if (token != isolate(run_generation())) return(invisible(NULL))

      current <- append_sequential_phack_stage(
        isolate(simulation_data()), trace, stage_index
      )
      simulation_data(current)
      selected_rep(rep_id)
      updateSelectInput(session, "stage_index", selected = as.character(stage_index))

      final_stage <- length(current$stage_labels) - 1L
      if (stage_index < final_stage) {
        later::later(
          function() process_step(rep_id, stage_index + 1L, trace),
          delay = config$delay
        )
      } else if (rep_id < config$n_reps) {
        later::later(
          function() process_step(rep_id + 1L, 0L, NULL),
          delay = config$delay
        )
      } else {
        updateActionButton(session, "run_simulation", label = "Run simulation")
        validation <- validate_phack_grid_simulation(current)
        if (!isTRUE(validation$passed[1])) {
          showNotification(
            paste("Trace consistency check failed:", validation$details[1]),
            type = "error", duration = NULL
          )
        }
      }
      invisible(NULL)
    }

    later::later(function() process_step(1L, 0L, NULL), delay = 0.05)
  }, ignoreInit = TRUE)

  observeEvent(input$selected_rep, {
    selected_rep(as.integer(input$selected_rep))
  }, ignoreInit = TRUE)

  current_rows <- reactive({
    sim <- simulation_data()
    req(sim, input$stage_index)
    sequential_stream_stage_rows(sim, as.integer(input$stage_index))
  })

  # Metrics use only the study-stage rows that have been published so far.
  output$summary_cards <- renderUI({
    sim <- simulation_data()
    if (is.null(sim)) {
      return(div(
        class = "summary-grid",
        div(class = "summary-card placeholder-card", span("Current significant rate"), strong("--"), tags$small("Available after simulation")),
        div(class = "summary-card red-card placeholder-card", span("Converted"), strong("--"), tags$small("Baseline nonsignificant to significant")),
        div(class = "summary-card blue-card placeholder-card", span("Baseline significant"), strong("--"), tags$small("Significant before p-hacking")),
        div(class = "summary-card amber-card placeholder-card", span("Lowered, not significant"), strong("--"), tags$small("Lower p, still above alpha")),
        div(class = "summary-card placeholder-card", span("Errors"), strong("--"), tags$small("Execution problems"))
      ))
    }
    rows <- current_rows()
    processed <- rows$status != "waiting"
    processed_n <- sum(processed)
    rate <- if (processed_n == 0L) NA_real_ else mean(rows$reported_significant[processed], na.rm = TRUE)
    div(
      class = "summary-grid",
      div(class = "summary-card", span("Current significant rate"), strong(ifelse(is.na(rate), "--", sprintf("%.1f%%", 100 * rate))), tags$small(paste(processed_n, "of", sim$n_reps, "published at this stage"))),
      div(class = "summary-card red-card", span("Converted"), strong(sum(rows$status == "converted", na.rm = TRUE))),
      div(class = "summary-card blue-card", span("Baseline significant"), strong(sum(rows$status == "baseline_significant", na.rm = TRUE))),
      div(class = "summary-card amber-card", span("Lowered, not significant"), strong(sum(rows$status == "lowered_nonsignificant", na.rm = TRUE))),
      div(class = "summary-card", span("Errors"), strong(sum(rows$status == "error", na.rm = TRUE)))
    )
  })

  output$live_progress <- renderUI({
    sim <- simulation_data()
    if (is.null(sim)) return(NULL)
    percent <- 100 * sim$published_steps / sim$total_steps
    current_text <- if (isTRUE(sim$running)) {
      paste0("Study ", sim$active_rep, " | stage ", sim$active_stage, " of ", length(sim$stage_labels) - 1L)
    } else {
      paste(sim$n_reps, "studies completed")
    }
    div(
      class = paste("live-progress", if (isTRUE(sim$running)) "is-running" else "is-complete"),
      div(
        class = "live-progress-copy",
        strong(if (isTRUE(sim$running)) "Publishing the sequential trace" else "Simulation complete"),
        span(paste0(current_text, " | ", sim$published_steps, "/", sim$total_steps, " study-stages"))
      ),
      div(class = "live-progress-track", div(class = "live-progress-fill", style = sprintf("width: %.2f%%;", percent)))
    )
  })

  output$stage_subtitle <- renderUI({
    sim <- simulation_data()
    if (is.null(sim)) return(p(class = "stage-status awaiting", "Awaiting simulation"))
    rows <- current_rows()
    published_n <- sum(rows$status != "waiting")
    p(class = "stage-status", sprintf(
      "Stage %d: %s | %d/%d published",
      rows$stage_index[1], rows$stage_label[1], published_n, sim$n_reps
    ))
  })

  output$grid_content <- renderUI({
    sim <- simulation_data()
    if (is.null(sim)) {
      return(.empty_panel(
        "1",
        "Run the selected analysis plan",
        "The grid will fill with one square per simulated study. Colors update when you change the displayed stage."
      ))
    }
    rows <- current_rows()
    tiles <- lapply(seq_len(nrow(rows)), function(i) {
      row <- rows[i, ]
      tooltip <- paste0(
        "Study ", row$rep_id,
        " | seed ", row$seed,
        " | baseline p=", ifelse(is.na(row$baseline_p), "NA", signif(row$baseline_p, 5)),
        " | current p=", ifelse(is.na(row$p_value), "NA", signif(row$p_value, 5)),
        " | ", row$status
      )
      div(
        class = paste("study-tile", row$status, if (row$rep_id == selected_rep()) "selected" else ""),
        title = tooltip,
        role = if (row$status == "waiting") "img" else "button",
        tabindex = if (row$status == "waiting") "-1" else "0",
        `aria-label` = tooltip,
        onclick = if (row$status == "waiting") NULL else sprintf("Shiny.setInputValue('selected_rep', %d, {priority: 'event'});", row$rep_id)
      )
    })
    div(class = "study-grid", tiles)
  })

  output$path_content <- renderUI({
    if (is.null(simulation_data())) {
      return(.empty_panel(
        "2",
        "Select a study from the completed grid",
        "Its p-value trajectory will appear here, making the effect of each ordered p-hack visible."
      ))
    }
    plotOutput("study_path_plot", height = "320px")
  })

  output$audit_content <- renderUI({
    if (is.null(simulation_data())) {
      return(.empty_panel(
        "3",
        "Inspect the analysis decisions",
        "After selecting a square, this panel will explain which DV, sample, test, or model was chosen at every step."
      ))
    }
    tagList(uiOutput("selected_study_heading"), tableOutput("trace_table"))
  })

  output$candidate_content <- renderUI({
    if (is.null(simulation_data())) {
      return(.empty_panel(
        "4",
        "Compare all attempted analyses",
        "Choose a completed stage to see the full candidate set and the exact result selected by the R p-hack function."
      ))
    }
    tableOutput("candidate_table")
  })

  output$selected_study_heading <- renderUI({
    sim <- simulation_data()
    req(sim)
    tags$p(class = "panel-note", paste("Study", selected_rep(), "- seed", sim$base_seed + selected_rep()))
  })

  output$trace_table <- renderTable({
    sim <- simulation_data()
    req(sim)
    rows <- sim$frames[sim$frames$rep_id == selected_rep(), , drop = FALSE]
    data.frame(
      Stage = rows$stage_index,
      Step = rows$stage_label,
      DV = rows$selected_dv,
      Detail = rows$selected_detail,
      `p-value` = signif(suppressWarnings(as.numeric(rows$p_value)), 5),
      Status = rows$status,
      check.names = FALSE
    )
  }, striped = TRUE, bordered = FALSE, spacing = "s")

  output$study_path_plot <- renderPlot({
    sim <- simulation_data()
    req(sim)
    rows <- sim$frames[sim$frames$rep_id == selected_rep(), , drop = FALSE]
    rows$p_value <- suppressWarnings(as.numeric(rows$p_value))
    valid <- !is.na(rows$p_value)
    validate(need(any(valid), "No valid p-values for this study."))
    rows <- rows[valid, ]
    y_max <- min(1, max(c(rows$p_value, sim$alpha * 2), na.rm = TRUE) * 1.08)
    plot(
      rows$stage_index, rows$p_value,
      type = "b", pch = 19, lwd = 2, col = "#315f85",
      xaxt = "n", xlab = "Ordered analysis stage", ylab = "p-value",
      xlim = c(0, max(1L, length(sim$stage_labels) - 1L)),
      ylim = c(0, y_max), main = paste("Study", selected_rep())
    )
    axis(1, at = rows$stage_index, labels = rows$stage_index)
    abline(h = sim$alpha, col = "#d94b45", lty = 2, lwd = 2)
    legend(
      "topright",
      legend = paste0("alpha = ", sim$alpha),
      col = "#d94b45", lty = 2, lwd = 2,
      bty = "n", cex = 0.8
    )
  })

  output$candidate_table <- renderTable({
    sim <- simulation_data()
    req(sim)
    candidates <- sim$candidates
    selected_frame <- sim$frames[
      sim$frames$rep_id == selected_rep() &
        sim$frames$stage_index == as.integer(input$stage_index),
      , drop = FALSE
    ]
    if (nrow(selected_frame) == 0) {
      return(data.frame(Message = "This study has not reached the selected stage yet."))
    }
    if (as.integer(input$stage_index) == 0L) {
      return(data.frame(Message = "The preregistered baseline has no candidate-search table."))
    }
    if (nrow(candidates) == 0) return(data.frame(Message = "No candidate table was produced at this stage."))
    rows <- candidates[
      candidates$rep_id == selected_rep() &
        candidates$stage_index == as.integer(input$stage_index),
      , drop = FALSE
    ]
    if (nrow(rows) == 0) return(data.frame(Message = "No candidate table for this study and stage."))

    keep <- intersect(
      c("candidate_label", "p_value", "selected", "n_group_1", "n_group_2", "n_excluded", "formula"),
      names(rows)
    )
    display <- rows[keep]
    names(display) <- c(
      candidate_label = "Candidate", p_value = "p-value", selected = "Selected",
      n_group_1 = "n group 1", n_group_2 = "n group 2",
      n_excluded = "Excluded", formula = "Formula"
    )[names(display)]
    if ("p-value" %in% names(display)) display[["p-value"]] <- signif(as.numeric(display[["p-value"]]), 7)
    display
  }, striped = TRUE, bordered = FALSE, spacing = "s")

}


shinyApp(ui, server)
