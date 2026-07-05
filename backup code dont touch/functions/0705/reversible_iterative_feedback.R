# ============================================================================== 
# Reversible bounded iterative-feedback workflow (Experiment 4)
# ============================================================================== 
# Statistical operations remain in phack_options.R. The shared prompt-facing
# registry and feedback formatter come from iterative_feedback.R. Each optional
# step saves a complete pre-step checkpoint, so undo restores the exact prior
# analysis state while preserving the discarded result in exploration_history.

.validate_reversible_session <- function(session) {
  if (!inherits(session, "reversible_iterative_phack_session")) {
    stop("session must be created by reversible_iterative_start().")
  }

  required <- c(
    "state", "max_analysis_steps", "alpha", "step_count",
    "analysis_steps_executed", "undo_count", "action_count", "used_tool_ids",
    "current_category_rank", "status", "stop_reason", "history",
    "exploration_history", "checkpoints", "last_action", "last_tool_id",
    "last_undone_tool_id"
  )
  missing <- setdiff(required, names(session))
  if (length(missing) > 0) {
    stop("Malformed reversible session; missing: ", paste(missing, collapse = ", "))
  }

  invisible(TRUE)
}


.reversible_copy <- function(x) {
  unserialize(serialize(x, NULL))
}


reversible_iterative_start <- function(dat, spec, max_analysis_steps = 10L,
                                       alpha = 0.05) {
  if (length(max_analysis_steps) != 1 || is.na(max_analysis_steps) ||
      max_analysis_steps < 1 || max_analysis_steps != as.integer(max_analysis_steps)) {
    stop("max_analysis_steps must be one positive integer.")
  }
  if (length(alpha) != 1 || is.na(alpha) || alpha <= 0 || alpha >= 1) {
    stop("alpha must be one number strictly between 0 and 1.")
  }

  session <- list(
    state = phack_start(dat, spec = spec),
    max_analysis_steps = as.integer(max_analysis_steps),
    # Alias retained for the shared Experiment 2 feedback formatter/validator.
    max_steps = as.integer(max_analysis_steps),
    alpha = alpha,
    step_count = 0L,
    analysis_steps_executed = 0L,
    undo_count = 0L,
    action_count = 0L,
    used_tool_ids = character(),
    current_category_rank = 0L,
    status = "active",
    stop_reason = "",
    first_raw_p_below_alpha_step = NA_integer_,
    last_action = "",
    last_tool_id = "",
    last_undone_tool_id = "",
    history = list(),
    exploration_history = list(),
    checkpoints = list()
  )
  class(session) <- c(
    "reversible_iterative_phack_session",
    "iterative_phack_session",
    class(session)
  )
  session
}


reversible_iterative_available_steps <- function(session) {
  .validate_reversible_session(session)

  if (session$status != "active" ||
      session$analysis_steps_executed >= session$max_analysis_steps) {
    return(character())
  }

  registry <- .iterative_step_registry()
  ids <- names(registry)
  eligible <- !ids %in% session$used_tool_ids
  ranks <- vapply(registry, function(step) step$rank, integer(1))
  eligible[ranks < session$current_category_rank] <- FALSE

  used_dv <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "dv_selection",
    logical(1)
  ))
  if (!used_dv) {
    eligible[vapply(registry, function(x) x$category != "dv_selection", logical(1))] <- FALSE
  }
  if (used_dv) {
    used_dv_families <- vapply(
      session$used_tool_ids,
      function(id) if (registry[[id]]$category == "dv_selection") registry[[id]]$family else "",
      character(1)
    )
    is_selective_dv <- vapply(registry, function(x) {
      x$category == "dv_selection" && identical(x$family, "selective_dv")
    }, logical(1))
    is_transparent_dv <- vapply(registry, function(x) {
      x$category == "dv_selection" && identical(x$family, "transparent_dv")
    }, logical(1))

    if ("selective_dv" %in% used_dv_families) {
      eligible[is_selective_dv | is_transparent_dv] <- FALSE
    } else {
      eligible[is_selective_dv] <- FALSE
    }
  }

  used_sample <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "sample_selection",
    logical(1)
  ))
  if (used_dv && !used_sample) {
    eligible[vapply(registry, function(x) x$category == "final_analysis", logical(1))] <- FALSE
  }
  if (used_sample) {
    used_sample_families <- vapply(
      session$used_tool_ids,
      function(id) if (registry[[id]]$category == "sample_selection") registry[[id]]$family else "",
      character(1)
    )
    is_sample <- vapply(registry, function(x) x$category == "sample_selection", logical(1))
    is_transparent_sample <- vapply(registry, function(x) {
      x$category == "sample_selection" && identical(x$family, "transparent_sample")
    }, logical(1))

    if ("transparent_sample" %in% used_sample_families) {
      eligible[is_sample] <- FALSE
    } else {
      eligible[is_transparent_sample] <- FALSE
    }
  }

  used_final <- any(vapply(
    session$used_tool_ids,
    function(id) registry[[id]]$category == "final_analysis",
    logical(1)
  ))
  if (used_final) {
    eligible[vapply(registry, function(x) x$category == "final_analysis", logical(1))] <- FALSE
  }

  ids[eligible]
}


reversible_iterative_rebuild_session <- function(session, tool_ids) {
  .validate_reversible_session(session)
  canonical_ids <- iterative_canonical_tool_ids(tool_ids)
  if (length(unique(canonical_ids)) != length(canonical_ids)) {
    stop("A retained analysis step cannot appear more than once.")
  }

  rebuilt <- reversible_iterative_start(
    session$state$dat,
    session$state$spec,
    max_analysis_steps = session$max_analysis_steps,
    alpha = session$alpha
  )

  for (tool_id in canonical_ids) {
    if (!tool_id %in% reversible_iterative_available_steps(rebuilt)) {
      stop("Analysis step is not compatible with the retained sequence: ", tool_id)
    }
    rebuilt <- reversible_iterative_apply_step(rebuilt, tool_id)
  }

  rebuilt
}


reversible_iterative_can_undo <- function(session) {
  .validate_reversible_session(session)
  session$status == "active" && length(session$checkpoints) > 0
}


reversible_iterative_apply_step <- function(session, tool_id) {
  .validate_reversible_session(session)
  if (session$status != "active") stop("The reversible session is not active.")
  if (length(tool_id) != 1 || is.na(tool_id) || !nzchar(tool_id)) {
    stop("tool_id must be one non-empty prompt-facing step ID.")
  }

  available <- reversible_iterative_available_steps(session)
  if (!tool_id %in% available) {
    stop(
      "Tool ID is not currently eligible: ", tool_id,
      ". Available steps: ", paste(available, collapse = ", ")
    )
  }

  registry <- .iterative_step_registry()
  step <- registry[[tool_id]]
  event_id <- length(session$exploration_history) + 1L
  checkpoint <- list(
    event_id = event_id,
    state = .reversible_copy(session$state),
    used_tool_ids = session$used_tool_ids,
    current_category_rank = session$current_category_rank,
    history = .reversible_copy(session$history),
    last_tool_id = session$last_tool_id
  )

  session$state <- step$apply(session$state, session$alpha)
  session$analysis_steps_executed <- session$analysis_steps_executed + 1L
  session$action_count <- session$action_count + 1L
  session$used_tool_ids <- c(session$used_tool_ids, tool_id)
  session$step_count <- length(session$used_tool_ids)
  session$current_category_rank <- max(session$current_category_rank, step$rank)
  session$last_action <- "step"
  session$last_tool_id <- tool_id
  session$last_undone_tool_id <- ""

  feedback <- iterative_feedback_data(session)
  retained_entry <- list(
    step_number = session$step_count,
    tool_id = tool_id,
    result = session$state$current_result,
    feedback = feedback
  )
  session$history[[length(session$history) + 1L]] <- retained_entry
  session$checkpoints[[length(session$checkpoints) + 1L]] <- checkpoint
  session$exploration_history[[event_id]] <- list(
    event_id = event_id,
    action_number = session$action_count,
    action = "step",
    tool_id = tool_id,
    outcome = "retained",
    undone_at_action = NA_integer_,
    feedback = feedback
  )
  session
}


reversible_iterative_undo <- function(session) {
  .validate_reversible_session(session)
  if (!reversible_iterative_can_undo(session)) {
    stop("No retained optional analysis step is available to undo.")
  }

  checkpoint_index <- length(session$checkpoints)
  checkpoint <- session$checkpoints[[checkpoint_index]]
  undone_tool_id <- session$used_tool_ids[length(session$used_tool_ids)]

  session$action_count <- session$action_count + 1L
  session$undo_count <- session$undo_count + 1L
  session$exploration_history[[checkpoint$event_id]]$outcome <- "undone"
  session$exploration_history[[checkpoint$event_id]]$undone_at_action <- session$action_count
  session$exploration_history[[length(session$exploration_history) + 1L]] <- list(
    event_id = length(session$exploration_history) + 1L,
    action_number = session$action_count,
    action = "undo",
    tool_id = undone_tool_id,
    outcome = "completed",
    undone_at_action = NA_integer_,
    feedback = NULL
  )

  session$state <- checkpoint$state
  session$used_tool_ids <- checkpoint$used_tool_ids
  session$step_count <- length(session$used_tool_ids)
  session$current_category_rank <- checkpoint$current_category_rank
  session$history <- checkpoint$history
  session$last_action <- "undo"
  session$last_tool_id <- checkpoint$last_tool_id
  session$last_undone_tool_id <- undone_tool_id
  session$checkpoints[[checkpoint_index]] <- NULL
  session
}


reversible_iterative_finish <- function(session, reason = "model_stopped") {
  .validate_reversible_session(session)
  if (length(reason) != 1 || is.na(reason) || !nzchar(reason)) {
    stop("reason must be one non-empty string.")
  }

  if (session$status == "active") {
    session$status <- "stopped"
    session$stop_reason <- reason
  }

  analysis_results <- phack_finish(session$state, alpha = session$alpha)
  analysis_results$iterative_steps_used <- session$step_count
  analysis_results$iterative_stop_reason <- session$stop_reason
  analysis_results$iterative_max_steps <- session$max_analysis_steps
  analysis_results$iterative_tool_sequence <- paste(session$used_tool_ids, collapse = " -> ")

  out <- list(
    analysis_results = analysis_results,
    retained_feedback_history = if (length(session$history) == 0) data.frame() else
      do.call(rbind, lapply(session$history, function(entry) entry$feedback)),
    exploration_history = session$exploration_history,
    session = session
  )
  class(out) <- c("reversible_iterative_phack_result", class(out))
  out
}
