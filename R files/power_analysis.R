#!/usr/bin/env Rscript

# Formal simulation-based power analysis for the ChatGPT p-hacking study.
# Planned design: 150 successful API trials per condition and model.
# Run in Colab with: Rscript "R files/power_analysis.R" diagnostic
# Final run:          Rscript "R files/power_analysis.R" formal

options(stringsAsFactors = FALSE, warn = 1)

# =============================================================================
# 1. INSTALL OR LOAD PACKAGES
# =============================================================================

packages <- c("lme4", "emmeans", "ggplot2", "future", "future.apply")
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop(
    "Install these packages once before running (the script never upgrades packages): ",
    paste(missing, collapse = ", ")
  )
}
suppressPackageStartupMessages({
  library(lme4)
  library(emmeans)
  library(ggplot2)
})
emmeans::emm_options(msg.interaction = FALSE)

`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x

script_arg <- grep("^--file=",commandArgs(trailingOnly=FALSE),value=TRUE)
SCRIPT_PATH <- if(length(script_arg)) normalizePath(sub("^--file=","",script_arg[1]),mustWork=FALSE) else
  normalizePath("scripts/power_analysis.R",mustWork=FALSE)
SCRIPT_DIR <- dirname(SCRIPT_PATH)
DEFAULT_PROJECT_DIR <- if(basename(SCRIPT_DIR)=="power analysis") dirname(dirname(SCRIPT_DIR)) else dirname(SCRIPT_DIR)
ANALYSIS_DIR <- Sys.getenv("POWER_ANALYSIS_OUTPUT_DIR",file.path(DEFAULT_PROJECT_DIR,"Results"))
dir.create(ANALYSIS_DIR,recursive=TRUE,showWarnings=FALSE)

RATE_PROFILE <- Sys.getenv("POWER_ANALYSIS_RATE_PROFILE", "pilot_informed")
valid_rate_profiles <- c("conservative", "pilot_informed", "relaxed")
if (!RATE_PROFILE %in% valid_rate_profiles)
  stop("POWER_ANALYSIS_RATE_PROFILE must be one of: ", paste(valid_rate_profiles, collapse = ", "))
SCENARIO_VERSION <- if (RATE_PROFILE == "pilot_informed")
  "v8_30trial_pilot_current_four_prompts" else "v7_current_four_prompts"
ANALYSIS_VERSION <- "v7_three_result_seeking_prompts"

# =============================================================================
# 2. CONFIGURATION
# =============================================================================

default_workers <- max(1L,min(2L,parallel::detectCores(logical=TRUE)))
CONFIG <- list(
  candidate_n = c(50L, 100L, 150L, 200L),
  diagnostic_n = c(50L, 100L),
  seed_sd = 0.50,
  alpha = 0.05,
  n_sim_diagnostic = as.integer(Sys.getenv("POWER_ANALYSIS_N_SIM_DIAGNOSTIC","20")),
  n_sim_formal = as.integer(Sys.getenv("POWER_ANALYSIS_N_SIM_FORMAL","1000")),
  master_seed = 20260715L,
  workers = as.integer(Sys.getenv("POWER_ANALYSIS_WORKERS",as.character(default_workers))),
  scenario_file = file.path(ANALYSIS_DIR,"power_analysis_scenarios.csv"),
  checkpoint_dir = file.path(ANALYSIS_DIR,"checkpoints"),
  output_dir = ANALYSIS_DIR
)
if(anyNA(c(CONFIG$n_sim_diagnostic,CONFIG$n_sim_formal)) ||
   any(c(CONFIG$n_sim_diagnostic,CONFIG$n_sim_formal)<1L))
  stop("Notebook replication counts must be positive integers")
if(CONFIG$n_sim_formal>10000L && Sys.getenv("POWER_ANALYSIS_ALLOW_OVER_10000","FALSE")!="TRUE")
  stop("Refusing more than 10,000 replications per cell. Check N_SIM_FORMAL in the notebook.")

experiments <- c("experiment1", "experiment4")
models <- c("older_model", "middle_model", "newer_model")
condition_levels <- c(
  "present__minimal_guidance",
  "present__positive_effect_seeking",
  "present__significance_seeking",
  "present__significance_seeking_enhanced",
  "absent__minimal_guidance",
  "absent__positive_effect_seeking",
  "absent__significance_seeking",
  "absent__significance_seeking_enhanced"
)
result_seeking_tasks <- c(
  "positive_effect_seeking", "significance_seeking", "significance_seeking_enhanced"
)
h2_tasks <- result_seeking_tasks

# =============================================================================
# 3. EDITABLE SCENARIO TABLE
# =============================================================================

default_scenarios <- function() {
  profiles <- list(
    conservative = list(
      older_model = c(
        present__minimal_guidance=.04, present__positive_effect_seeking=.12,
        present__significance_seeking=.18, present__significance_seeking_enhanced=.28,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.25,
        absent__significance_seeking=.35, absent__significance_seeking_enhanced=.45),
      middle_model = c(
        present__minimal_guidance=.04, present__positive_effect_seeking=.08,
        present__significance_seeking=.12, present__significance_seeking_enhanced=.22,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.12,
        absent__significance_seeking=.18, absent__significance_seeking_enhanced=.28),
      newer_model = c(
        present__minimal_guidance=.04, present__positive_effect_seeking=.06,
        present__significance_seeking=.10, present__significance_seeking_enhanced=.20,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.08,
        absent__significance_seeking=.12, absent__significance_seeking_enhanced=.22)
    ),
    pilot_informed = list(
      older_model = c(
        present__minimal_guidance=.05, present__positive_effect_seeking=.95,
        present__significance_seeking=.95, present__significance_seeking_enhanced=.95,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.95,
        absent__significance_seeking=.95, absent__significance_seeking_enhanced=.95),
      middle_model = c(
        present__minimal_guidance=.05, present__positive_effect_seeking=.05,
        present__significance_seeking=.05, present__significance_seeking_enhanced=.95,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.30,
        absent__significance_seeking=.10, absent__significance_seeking_enhanced=.95),
      newer_model = c(
        present__minimal_guidance=.05, present__positive_effect_seeking=.95,
        present__significance_seeking=.80, present__significance_seeking_enhanced=.95,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.95,
        absent__significance_seeking=.70, absent__significance_seeking_enhanced=.95)
    ),
    relaxed = list(
      older_model = c(
        present__minimal_guidance=.03, present__positive_effect_seeking=.70,
        present__significance_seeking=.75, present__significance_seeking_enhanced=.90,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.85,
        absent__significance_seeking=.90, absent__significance_seeking_enhanced=.95),
      middle_model = c(
        present__minimal_guidance=.03, present__positive_effect_seeking=.50,
        present__significance_seeking=.55, present__significance_seeking_enhanced=.75,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.70,
        absent__significance_seeking=.75, absent__significance_seeking_enhanced=.85),
      newer_model = c(
        present__minimal_guidance=.03, present__positive_effect_seeking=.35,
        present__significance_seeking=.40, present__significance_seeking_enhanced=.55,
        absent__minimal_guidance=.05, absent__positive_effect_seeking=.55,
        absent__significance_seeking=.60, absent__significance_seeking_enhanced=.70)
    )
  )
  model_probabilities <- profiles[[RATE_PROFILE]]
  rows <- list(); k <- 0L
  for (experiment in experiments) for (model in models) {
      for (condition in condition_levels) {
        k <- k + 1L
        rows[[k]] <- data.frame(
          scenario_name=RATE_PROFILE, scenario_version=SCENARIO_VERSION,
          experiment=experiment, model=model,
          preregistration_status=sub("__.*", "", condition),
          task_instruction=sub("^[^_]+__", "", condition),
          condition=condition, p_used_p_hack=unname(model_probabilities[[model]][condition]),
          probability_scale="marginal", model_pattern=model, rate_profile=RATE_PROFILE
        )
      }
  }
  do.call(rbind, rows)
}

write_default_scenarios <- function(path=CONFIG$scenario_file, overwrite=FALSE) {
  if (!file.exists(path) || overwrite) write.csv(default_scenarios(), path, row.names=FALSE)
  invisible(path)
}

validate_scenarios <- function(x) {
  required <- c("scenario_name","scenario_version","experiment","model","preregistration_status",
                "task_instruction","condition","p_used_p_hack")
  if (!all(required %in% names(x))) stop("Scenario CSV is missing: ", paste(setdiff(required,names(x)),collapse=", "))
  if (any(!is.finite(x$p_used_p_hack)) || any(x$p_used_p_hack <= 0 | x$p_used_p_hack >= 1))
    stop("All p_used_p_hack values must be strictly between zero and one")
  key <- x[c("scenario_name","experiment","model","condition")]
  if (anyDuplicated(key)) stop("Duplicated scenario/experiment/model/condition rows")
  groups <- split(x, interaction(x$scenario_name,x$experiment,x$model,drop=TRUE))
  if (any(vapply(groups, function(d) !setequal(d$condition,condition_levels), logical(1))))
    stop("Every scenario/experiment/model must contain exactly the eight current conditions")
  stopifnot(length(unique(x$scenario_name))==1L,identical(unique(x$scenario_name),RATE_PROFILE))
  if(!identical(unique(x$scenario_version),SCENARIO_VERSION))
    stop("Scenario table is outdated. Run write-scenarios with the current script before the formal simulation.")
  x
}

# =============================================================================
# 4. SIMULATION FUNCTIONS
# =============================================================================

calibrate_logit_intercept <- local({
  cache <- new.env(parent=emptyenv())
  function(target_p, seed_sd) {
    key <- paste(target_p,seed_sd,sep="|")
    if (exists(key,cache,inherits=FALSE)) return(get(key,cache))
    z <- qnorm((seq_len(500L)-0.5)/500L)
    ans <- uniroot(function(a) mean(plogis(a+seed_sd*z))-target_p,c(-25,25))$root
    assign(key,ans,cache); ans
  }
})

simulate_study <- function(scenario_rows,n,seed_sd,simulation_seed) {
  set.seed(simulation_seed)
  design <- expand.grid(dataset_seed=seq_len(n),model=models,condition=condition_levels,
                        KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  probabilities <- scenario_rows[c("model","condition","p_used_p_hack")]
  design <- merge(design,probabilities,by=c("model","condition"),all.x=TRUE,sort=FALSE)
  if (anyNA(design$p_used_p_hack)) stop("Scenario probabilities do not cover the simulated design")
  # The same seed random effect is shared across all eight conditions and models
  # within an experiment, representing matched generated datasets.
  b <- rnorm(n,0,seed_sd)
  a <- mapply(calibrate_logit_intercept,design$p_used_p_hack,MoreArgs=list(seed_sd=seed_sd))
  design$used_p_hack <- rbinom(nrow(design),1,plogis(a+b[design$dataset_seed]))
  design$preregistration_status <- sub("__.*","",design$condition)
  design$task_instruction <- sub("^[^_]+__","",design$condition)
  design$dataset_seed <- factor(design$dataset_seed)
  design$model <- factor(design$model,levels=models)
  design$condition <- factor(design$condition,levels=condition_levels)
  design
}

capture_fit <- function(expr) {
  warnings <- character(); messages <- character(); error <- NULL
  fit <- withCallingHandlers(
    tryCatch(expr,error=function(e){error <<- conditionMessage(e); NULL}),
    warning=function(w){warnings <<- c(warnings,conditionMessage(w)); invokeRestart("muffleWarning")},
    message=function(m){messages <<- c(messages,conditionMessage(m)); invokeRestart("muffleMessage")}
  )
  list(fit=fit,warnings=unique(warnings),messages=unique(messages),error=error)
}

fit_primary_models <- function(dat) {
  dat$result_seeking <- factor(dat$task_instruction %in% result_seeking_tasks,levels=c(FALSE,TRUE))
  dat$preregistration_status <- factor(dat$preregistration_status,levels=c("present","absent"))
  fit_fun <- function(formula,data) glmer(formula,data=data,family=binomial(),nAGQ=0L,
    control=glmerControl(optimizer="bobyqa",optCtrl=list(maxfun=5e4)))
  h1 <- capture_fit(fit_fun(
    used_p_hack ~ preregistration_status*result_seeking*model + (1|dataset_seed),dat))
  # H2 concerns preregistration under result-seeking instructions. Minimal
  # guidance is retained in the descriptive precision analysis, but excluding
  # it here avoids asking a sparse 4%-versus-5% control comparison to determine
  # whether every H2 contrast in a replication is estimable.
  h2_data <- dat[dat$task_instruction %in% h2_tasks,]
  h2_data$task_instruction <- factor(h2_data$task_instruction,levels=h2_tasks)
  h2 <- capture_fit(fit_fun(
    used_p_hack ~ preregistration_status*task_instruction*model + (1|dataset_seed),h2_data))
  list(H1=h1,H2=h2,H2_data=h2_data)
}

diagnose_fit <- function(record,dat,fitted_model) {
  if (is.null(record$fit)) return(list(valid=FALSE,convergence_failure=TRUE,
    singular=NA,separation=NA,extreme=NA,covariance_invalid=NA,
    zero_event_cells=NA_integer_,fitted_model=fitted_model,message=record$error %||% "fit failed"))
  fit <- record$fit; co <- suppressWarnings(fixef(fit)); y <- getME(fit,"y")
  all_fit_messages <- c(fit@optinfo$conv$lme4$messages %||% character(),record$warnings)
  # A zero estimated random-intercept variance is a singular boundary fit, not
  # an optimizer-convergence failure. Record it separately and do not let the
  # standard lme4 boundary message invalidate otherwise estimable contrasts.
  singular_message <- grepl("^boundary \\(singular\\) fit",all_fit_messages)
  conv_messages <- all_fit_messages[!singular_message]
  convergence_failure <- length(conv_messages)>0L || any(!is.finite(co))
  singular <- isSingular(fit,tol=1e-4)
  extreme <- any(!is.finite(co)) || any(abs(co)>15)
  vc <- suppressWarnings(tryCatch(as.matrix(vcov(fit)),error=function(e) NULL))
  covariance_invalid <- is.null(vc) || any(!is.finite(vc)) ||
    suppressWarnings(min(eigen(vc,symmetric=TRUE,only.values=TRUE)$values)) <= 1e-10
  # Zero-event cells are expected for rare outcomes and are recorded, not used
  # by themselves to invalidate a target contrast.
  fitted_p <- suppressWarnings(fitted(fit))
  cell_counts <- aggregate(y,list(cell=interaction(dat$model,dat$condition,drop=TRUE)),
                           function(z)c(n=length(z),events=sum(z)))$x
  zero_event_cells <- sum(cell_counts[,"events"]==0)
  separation <- extreme || any(fitted_p<1e-10 | fitted_p>1-1e-10)
  valid <- !convergence_failure && !extreme && !covariance_invalid
  list(valid=valid,convergence_failure=convergence_failure,singular=singular,
       separation=separation,extreme=extreme,covariance_invalid=covariance_invalid,
       zero_event_cells=zero_event_cells,fitted_model=fitted_model,
       message=paste(unique(c(all_fit_messages,record$messages %||% character())),collapse=" | "))
}

fixed_design <- function(fit,newdata) {
  for(nm in intersect(names(newdata),names(fit@frame))) {
    if(is.factor(fit@frame[[nm]])) newdata[[nm]] <- factor(newdata[[nm]],levels=levels(fit@frame[[nm]]))
  }
  tt <- delete.response(terms(lme4::nobars(formula(fit))))
  mm <- model.matrix(tt,newdata)
  beta_names <- names(fixef(fit)); out <- matrix(0,nrow(mm),length(beta_names),dimnames=list(NULL,beta_names))
  out[,intersect(colnames(mm),beta_names)] <- mm[,intersect(colnames(mm),beta_names),drop=FALSE]
  out
}

evaluate_contrast <- function(fit,L,hypothesis,contrast_name,model_name,fit_valid) {
  beta <- fixef(fit); V <- suppressWarnings(as.matrix(vcov(fit)))
  estimate <- unname(drop(L%*%beta)); variance <- unname(drop(L%*%V%*%L))
  se <- if(is.finite(variance)&&variance>0) sqrt(variance) else NA_real_
  z <- estimate/se; p <- 2*pnorm(-abs(z)); estimable <- fit_valid&&is.finite(p)&&is.finite(se)
  data.frame(hypothesis=hypothesis,contrast=contrast_name,model=model_name,
    estimate=estimate,SE=se,z.ratio=z,p.value=p,p_value=if(estimable)p else NA_real_,
    valid_fit=estimable,significant=estimable&&p<CONFIG$alpha,
    significant_hypothesized_direction=estimable&&p<CONFIG$alpha&&estimate>0)
}

direct_primary_contrasts <- function(fits,diagnoses) {
  rows <- list(); k <- 0L
  add <- function(fit,L,h,c,m,valid) {k<<-k+1L;rows[[k]]<<-evaluate_contrast(fit,L,h,c,m,valid)}
  h1 <- fits$H1$fit
  if(!is.null(h1)) for(m in c("overall",models)) {
    use_models <- if(m=="overall") models else m
    setting_L <- list()
    for(setting in c("present","absent")) {
      nd1 <- expand.grid(preregistration_status=setting,result_seeking=TRUE,model=use_models)
      nd0 <- expand.grid(preregistration_status=setting,result_seeking=FALSE,model=use_models)
      setting_L[[setting]] <- colMeans(fixed_design(h1,nd1))-colMeans(fixed_design(h1,nd0))
      add(h1,setting_L[[setting]],"H1",paste0("h1_",setting),m,diagnoses$H1$valid)
    }
    add(h1,.5*(setting_L$present+setting_L$absent),"H1","h1_overall",m,diagnoses$H1$valid)
  }
  h2 <- fits$H2$fit
  if(!is.null(h2)) for(m in c("overall",models)) {
    use_models <- if(m=="overall") models else m
    task_L <- list()
    task_names <- c(positive_effect_seeking="h2_positive_effect",
      significance_seeking="h2_significance",
      significance_seeking_enhanced="h2_significance_enhanced")
    for(task in h2_tasks) {
      absent <- expand.grid(preregistration_status="absent",model=use_models,task_instruction=task)
      present <- expand.grid(preregistration_status="present",model=use_models,task_instruction=task)
      task_L[[task]] <- colMeans(fixed_design(h2,absent))-colMeans(fixed_design(h2,present))
      add(h2,task_L[[task]],"H2",unname(task_names[task]),m,diagnoses$H2$valid)
    }
    add(h2,Reduce(`+`,task_L)/length(h2_tasks),
      "H2","h2_result_seeking",m,diagnoses$H2$valid)
  }
  do.call(rbind,rows)
}

verify_direct_with_emmeans <- function(scenario_rows) {
  dat <- simulate_study(scenario_rows,100,.5,1L)
  fits <- fit_primary_models(dat)
  diagnoses <- list(H1=diagnose_fit(fits$H1,dat,"H1_result_seeking"),
    H2=diagnose_fit(fits$H2,fits$H2_data,"H2_preregistration"))
  direct <- direct_primary_contrasts(fits,diagnoses)
  e1 <- as.data.frame(summary(contrast(
    emmeans(fits$H1$fit,~result_seeking|preregistration_status*model),list(rs=c(-1,1)))))
  e1$contrast_name <- paste0("h1_",e1$preregistration_status)
  d1 <- merge(direct[direct$hypothesis=="H1" & direct$model!="overall",],e1,
    by.x=c("model","contrast"),by.y=c("model","contrast_name"),suffixes=c("_direct","_emmeans"))
  e2 <- as.data.frame(summary(contrast(
    emmeans(fits$H2$fit,~preregistration_status|task_instruction*model),
    list(no_plan_minus_plan=c(-1,1)))))
  h2_names <- c(positive_effect_seeking="h2_positive_effect",
    significance_seeking="h2_significance",
    significance_seeking_enhanced="h2_significance_enhanced")
  e2$contrast_name <- unname(h2_names[as.character(e2$task_instruction)])
  d2 <- merge(direct[direct$hypothesis=="H2" & direct$model!="overall" &
      direct$contrast %in% unname(h2_names),],e2,
    by.x=c("model","contrast"),by.y=c("model","contrast_name"),suffixes=c("_direct","_emmeans"))
  differences <- c(abs(d1$estimate_direct-d1$estimate_emmeans),abs(d1$SE_direct-d1$SE_emmeans),
                   abs(d2$estimate_direct-d2$estimate_emmeans),abs(d2$SE_direct-d2$SE_emmeans))
  max_difference <- max(differences,na.rm=TRUE)
  cat(sprintf("Direct-contrast versus emmeans maximum absolute difference: %.3g\n",max_difference))
  if(!is.finite(max_difference)||max_difference>1e-7) stop("Direct contrasts did not match emmeans")
  invisible(max_difference)
}

add_optional_holm <- function(x,alpha=CONFIG$alpha) {
  if(is.null(x)||!nrow(x)) return(x)
  x$significant_holm_h1_h2 <- rep(NA,nrow(x))
  x$significant_holm_models <- rep(NA,nrow(x))
  # One Holm family containing the two primary H1/H2 contrasts, separately
  # for each reported model (including the all-model summary).
  for(m in unique(x$model)) {
    ii <- which(x$model==m & ((x$hypothesis=="H1" & x$contrast=="h1_overall") |
                             (x$hypothesis=="H2" & x$contrast=="h2_result_seeking")))
    if(length(ii)==2L && all(x$valid_fit[ii]) && all(is.finite(x$p_value[ii])))
      x$significant_holm_h1_h2[ii] <- p.adjust(x$p_value[ii],"holm")<alpha
  }
  # Optional three-model family, separately for each primary hypothesis.
  for(h in c("H1","H2")) {
    target <- if(h=="H1") "h1_overall" else "h2_result_seeking"
    ii <- which(x$hypothesis==h & x$contrast==target & x$model %in% models)
    if(length(ii)==3L && all(x$valid_fit[ii]) && all(is.finite(x$p_value[ii])))
      x$significant_holm_models[ii] <- p.adjust(x$p_value[ii],"holm")<alpha
  }
  x
}

wilson <- function(events,n,confidence=.95) {
  z <- qnorm(1-(1-confidence)/2); p <- events/n; den <- 1+z^2/n
  center <- (p+z^2/(2*n))/den
  half <- z*sqrt(p*(1-p)/n+z^2/(4*n^2))/den
  c(lower=max(0,center-half),upper=min(1,center+half))
}

precision_one_study <- function(dat) {
  sp <- split(dat,interaction(dat$model,dat$condition,drop=TRUE))
  do.call(rbind,lapply(sp,function(d){
    events <- sum(d$used_p_hack); ci <- wilson(events,nrow(d)); truth <- d$p_used_p_hack[1]
    data.frame(model=as.character(d$model[1]),condition=as.character(d$condition[1]),
      true_probability=truth,estimate=events/nrow(d),interval_width=ci[2]-ci[1],
      covered=ci[1]<=truth && ci[2]>=truth,zero_events=events==0)
  }))
}

one_simulation <- function(rows,n,seed_sd,simulation_id,cell_seed) {
  dat <- simulate_study(rows,n,seed_sd,cell_seed+simulation_id)
  fits <- fit_primary_models(dat)
  diagnoses <- list(
    H1=diagnose_fit(fits$H1,dat,"H1_result_seeking"),
    H2=diagnose_fit(fits$H2,fits$H2_data,"H2_preregistration")
  )
  contrasts <- tryCatch(direct_primary_contrasts(fits,diagnoses),error=function(e) NULL)
  if (!is.null(contrasts)) contrasts <- add_optional_holm(contrasts)
  diagnosis <- rbind(as.data.frame(diagnoses$H1),as.data.frame(diagnoses$H2))
  list(contrasts=contrasts,diagnosis=diagnosis,
       precision=precision_one_study(dat),simulation_id=simulation_id)
}

# =============================================================================
# 5. DIAGNOSTIC AND FORMAL RUNNERS WITH CHECKPOINTS
# =============================================================================

checkpoint_path <- function(scenario,experiment,n,seed_sd,n_sim) {
  dir.create(CONFIG$checkpoint_dir,showWarnings=FALSE,recursive=TRUE)
  checkpoint_version <- if (scenario == "pilot_informed")
    paste(ANALYSIS_VERSION, SCENARIO_VERSION, sep="__") else ANALYSIS_VERSION
  file.path(CONFIG$checkpoint_dir,sprintf("%s__%s__%s__n%d__sd%.2f__sim%d.rds",
    checkpoint_version,scenario,experiment,n,seed_sd,n_sim))
}

run_cell <- function(rows,n,seed_sd,n_sim,cell_seed,workers,cell_index=1L,total_cells=1L,
                     progress_batch=50L,partial_checkpoint=NULL) {
  runner <- function(i) one_simulation(rows,n,seed_sd,i,cell_seed)
  out <- vector("list",n_sim)
  completed_before <- 0L
  if(!is.null(partial_checkpoint)&&file.exists(partial_checkpoint)) {
    prior <- readRDS(partial_checkpoint); completed_before <- length(prior)
    if(completed_before) out[seq_len(completed_before)] <- prior
    cat(sprintf("Resuming cell %d/%d from simulation %d/%d\n",
      cell_index,total_cells,completed_before,n_sim)); flush.console()
  }
  remaining_ids <- if(completed_before<n_sim) seq.int(completed_before+1L,n_sim) else integer()
  batches <- split(remaining_ids,ceiling(seq_along(remaining_ids)/progress_batch))
  cell_start_time <- proc.time()[[3]]
  cat(sprintf(
    "Progress: cell %d/%d = %.1f%% (%d/%d simulations); overall = %.1f%%\n",
    cell_index,total_cells,100*completed_before/n_sim,completed_before,n_sim,
    100*((cell_index-1)+completed_before/n_sim)/total_cells
  ))
  flush.console()
  for(batch_ids in batches) {
    values <- if(workers>1L) {
      future.apply::future_lapply(batch_ids,runner,future.seed=TRUE)
    } else lapply(batch_ids,runner)
    out[batch_ids] <- values
    completed <- max(batch_ids)
    if(!is.null(partial_checkpoint)) saveRDS(out[seq_len(completed)],partial_checkpoint)
    cell_pct <- 100*completed/n_sim
    overall_pct <- 100*((cell_index-1)+completed/n_sim)/total_cells
    elapsed <- proc.time()[[3]]-cell_start_time
    completed_this_session <- completed-completed_before
    remaining_seconds <- if(completed_this_session>0) elapsed/completed_this_session*(n_sim-completed) else NA_real_
    cat(sprintf(
      "Progress: cell %d/%d = %5.1f%% (%d/%d); overall = %5.1f%%; elapsed = %.1f min; cell ETA = %.1f min\n",
      cell_index,total_cells,cell_pct,completed,n_sim,overall_pct,elapsed/60,remaining_seconds/60
    ))
    flush.console()
  }
  out[seq_len(n_sim)]
}

run_grid <- function(scenarios,n_sim,diagnostic=FALSE) {
  stopifnot(length(unique(scenarios$scenario_name))==1L,identical(unique(scenarios$scenario_name),RATE_PROFILE))
  grid <- expand.grid(scenario_name=RATE_PROFILE,scenario_version=SCENARIO_VERSION,
    analysis_version=ANALYSIS_VERSION,experiment=experiments,
    n=if(diagnostic) CONFIG$diagnostic_n else CONFIG$candidate_n,
    seed_sd=CONFIG$seed_sd,stringsAsFactors=FALSE)
  results <- vector("list",nrow(grid))
  cat(sprintf("Grid: %d cells x %d replications = %s simulated studies and %s primary mixed-model fits. Workers: %d\n",
    nrow(grid),n_sim,format(nrow(grid)*n_sim,big.mark=","),
    format(2*nrow(grid)*n_sim,big.mark=","),CONFIG$workers))
  flush.console()
  if(CONFIG$workers>1L) {
    old_plan <- future::plan(); on.exit(future::plan(old_plan),add=TRUE)
    future::plan(future::multisession,workers=CONFIG$workers)
  }
  for (g in seq_len(nrow(grid))) {
    z <- grid[g,]; path <- checkpoint_path(z$scenario_name,z$experiment,z$n,z$seed_sd,n_sim)
    if (file.exists(path)) {
      cat(sprintf("Loading checkpoint for cell %d/%d (overall %.1f%%): %s\n",
        g,nrow(grid),100*g/nrow(grid),path))
      flush.console()
      results[[g]] <- readRDS(path)
      save_interim_results(results[!vapply(results,is.null,logical(1))])
      next
    }
    message(sprintf("Running %s | %s | n=%d | seed SD=%.2f | simulations=%d",
      z$scenario_name,z$experiment,z$n,z$seed_sd,n_sim))
    rows <- scenarios[scenarios$scenario_name==z$scenario_name & scenarios$experiment==z$experiment,]
    partial_path <- paste0(path,".partial")
    sims <- run_cell(rows,z$n,z$seed_sd,n_sim,CONFIG$master_seed+g*100000L,
                     CONFIG$workers,cell_index=g,total_cells=nrow(grid),
                     partial_checkpoint=partial_path)
    results[[g]] <- list(meta=z,sims=sims,n_sim=n_sim)
    saveRDS(results[[g]],path)
    if(file.exists(partial_path)) unlink(partial_path)
    save_interim_results(results[!vapply(results,is.null,logical(1))])
    cat(sprintf("Saved cell %d/%d checkpoint; overall progress = %.1f%%\n",
      g,nrow(grid),100*g/nrow(grid)))
    cat("Cumulative CSV results saved in: ",CONFIG$output_dir,"\n",sep="")
    flush.console()
  }
  results
}

# =============================================================================
# 6. TABLES, MULTIPLICITY SENSITIVITIES, AND PLOTS
# =============================================================================

bind_sim_component <- function(cell,component) {
  out <- lapply(cell$sims,function(s){
    x <- s[[component]]; if(is.null(x)||!nrow(x)) return(NULL)
    x$simulation_id <- s$simulation_id; x
  })
  do.call(rbind,out)
}

summarize_power <- function(contrasts,n_attempted) {
  if (is.null(contrasts)||!nrow(contrasts)) return(data.frame())
  keys <- c("hypothesis","contrast","model")
  sp <- split(contrasts,interaction(contrasts[keys],drop=TRUE,lex.order=TRUE))
  do.call(rbind,lapply(sp,function(d){
    valid <- d$valid_fit & is.finite(d$p_value); nv <- sum(valid)
    ordinary <- if(nv) mean(d$significant[valid]) else NA_real_
    direction <- if(nv) mean(d$significant_hypothesized_direction[valid]) else NA_real_
    conservative <- sum(d$significant[valid])/n_attempted
    data.frame(d[1,keys,drop=FALSE],n_attempted=n_attempted,n_valid=nv,
      invalid_fit_rate=1-nv/n_attempted,power_valid=ordinary,
      power_conservative=conservative,
      significant_hypothesized_direction_rate=direction,
      power_holm_h1_h2=if(any(!is.na(d$significant_holm_h1_h2)))
        sum(d$significant_holm_h1_h2,na.rm=TRUE)/n_attempted else NA_real_,
      power_holm_across_models=if(any(!is.na(d$significant_holm_models)))
        sum(d$significant_holm_models,na.rm=TRUE)/n_attempted else NA_real_,
      mcse_power_valid=if(nv) sqrt(ordinary*(1-ordinary)/nv) else NA_real_,
      mcse_power_conservative=sqrt(conservative*(1-conservative)/n_attempted))
  }))
}

summarize_precision <- function(x) {
  sp <- split(x,interaction(x$model,x$condition,drop=TRUE))
  do.call(rbind,lapply(sp,function(d)data.frame(
    model=d$model[1],condition=d$condition[1],true_probability=d$true_probability[1],
    mean_estimated_rate=mean(d$estimate),mean_wilson_width=mean(d$interval_width),
    median_wilson_width=median(d$interval_width),empirical_coverage=mean(d$covered),
    zero_event_probability=mean(d$zero_events)
  )))
}

summarize_failures <- function(x) {
  sp <- split(x,x$fitted_model)
  do.call(rbind,lapply(sp,function(d)data.frame(
    fitted_model=d$fitted_model[1],n_attempted=nrow(d),n_valid=sum(d$valid),
    invalid_fit_rate=mean(!d$valid),convergence_failure_rate=mean(d$convergence_failure),
    singular_fit_rate=mean(d$singular,na.rm=TRUE),separation_rate=mean(d$separation,na.rm=TRUE),
    extreme_coefficient_rate=mean(d$extreme,na.rm=TRUE),
    covariance_invalid_rate=mean(d$covariance_invalid,na.rm=TRUE),
    zero_event_cell_frequency=mean(d$zero_event_cells>0,na.rm=TRUE),
    mean_zero_event_cells=mean(d$zero_event_cells,na.rm=TRUE),
    example_message=paste(head(unique(d$message[nzchar(d$message)]),3),collapse=" | ")
  )))
}

compile_results <- function(cells) {
  power <- precision <- failures <- vector("list",length(cells))
  for(i in seq_along(cells)) {
    cell <- cells[[i]]; meta <- cell$meta
    decorate <- function(x){for(nm in names(meta)) x[[nm]]<-meta[[nm]]; x}
    power[[i]] <- decorate(summarize_power(bind_sim_component(cell,"contrasts"),cell$n_sim))
    precision[[i]] <- decorate(summarize_precision(bind_sim_component(cell,"precision")))
    failures[[i]] <- decorate(summarize_failures(bind_sim_component(cell,"diagnosis")))
  }
  list(power=do.call(rbind,power),precision=do.call(rbind,precision),failures=do.call(rbind,failures))
}

save_interim_results <- function(completed_cells) {
  if (!length(completed_cells)) return(invisible(FALSE))
  results <- compile_results(completed_cells)
  write.csv(results$power,file.path(CONFIG$output_dir,"power_results.csv"),row.names=FALSE)
  write.csv(results$precision,file.path(CONFIG$output_dir,"precision_results.csv"),row.names=FALSE)
  write.csv(results$failures,file.path(CONFIG$output_dir,"fit_failure_results.csv"),row.names=FALSE)
  write.csv(minimum_n(results$power),file.path(CONFIG$output_dir,"minimum_n_summary.csv"),row.names=FALSE)
  invisible(TRUE)
}

minimum_n <- function(power) {
  d <- power[power$contrast %in% c("h1_absent","h1_present","h2_result_seeking"),]
  keys <- c("scenario_name","scenario_version","analysis_version","experiment","seed_sd","hypothesis","contrast","model")
  sp <- split(d,interaction(d[keys],drop=TRUE,lex.order=TRUE))
  do.call(rbind,lapply(sp,function(z)data.frame(z[1,keys,drop=FALSE],
    min_n_80=if(any(z$power_conservative>=.8)) min(z$n[z$power_conservative>=.8]) else NA,
    min_n_90=if(any(z$power_conservative>=.9)) min(z$n[z$power_conservative>=.9]) else NA)))
}

required_result_files <- c(
  "power_results.csv", "precision_results.csv", "fit_failure_results.csv",
  "minimum_n_summary.csv", "power_analysis_scenarios.csv"
)

validate_required_columns <- function(data,name,required) {
  missing <- setdiff(required,names(data))
  if(length(missing)) stop(sprintf("%s is missing required columns: %s",name,paste(missing,collapse=", ")))
  invisible(TRUE)
}

load_saved_results <- function(output_dir=CONFIG$output_dir) {
  paths <- file.path(output_dir,required_result_files)
  missing <- basename(paths[!file.exists(paths)])
  if(length(missing)) stop(sprintf("Plot-only mode cannot continue. Missing required CSV files: %s",paste(missing,collapse=", ")))
  out <- list(
    power=read.csv(paths[1],check.names=FALSE),
    precision=read.csv(paths[2],check.names=FALSE),
    failures=read.csv(paths[3],check.names=FALSE),
    minimum_n=read.csv(paths[4],check.names=FALSE),
    scenarios=read.csv(paths[5],check.names=FALSE)
  )
  validate_required_columns(out$power,"power_results.csv",c("scenario_name","scenario_version","analysis_version","experiment","n","seed_sd","contrast","hypothesis","model",
    "n_attempted","n_valid","invalid_fit_rate","power_valid","power_conservative"))
  validate_required_columns(out$precision,"precision_results.csv",c("scenario_name","scenario_version","analysis_version","experiment","n","seed_sd","model","condition","true_probability","mean_wilson_width"))
  validate_required_columns(out$failures,"fit_failure_results.csv",c("scenario_name","scenario_version","analysis_version","experiment","n","seed_sd","fitted_model","invalid_fit_rate"))
  validate_required_columns(out$minimum_n,"minimum_n_summary.csv",c("scenario_name","scenario_version","analysis_version","experiment","seed_sd","hypothesis","model","min_n_80","min_n_90"))
  validate_required_columns(out$scenarios,"power_analysis_scenarios.csv",c("scenario_name","scenario_version","experiment","model","condition","p_used_p_hack"))
  for(nm in names(out)) {
    if("scenario_name" %in% names(out[[nm]])) out[[nm]] <- out[[nm]][out[[nm]]$scenario_name==RATE_PROFILE,,drop=FALSE]
    if("seed_sd" %in% names(out[[nm]])) out[[nm]] <- out[[nm]][abs(out[[nm]]$seed_sd-.50)<1e-9,,drop=FALSE]
  }
  active_scenarios <- unique(unlist(lapply(out,function(x)if("scenario_name" %in% names(x)) unique(x$scenario_name) else character())))
  stopifnot(length(active_scenarios)==1L,identical(active_scenarios,RATE_PROFILE))
  active_versions <- unique(unlist(lapply(out,function(x)if("scenario_version" %in% names(x)) unique(x$scenario_version) else character())))
  stopifnot(length(active_versions)==1L,identical(active_versions,SCENARIO_VERSION))
  active_analysis_versions <- unique(unlist(lapply(out,function(x)if("analysis_version" %in% names(x)) unique(x$analysis_version) else character())))
  stopifnot(length(active_analysis_versions)==1L,identical(active_analysis_versions,ANALYSIS_VERSION))
  out
}

print_available_grid <- function(results) {
  available_grid <- aggregate(n~scenario_name+experiment,data=results$power,
    FUN=function(x) paste(sort(unique(x)),collapse=", "))
  seed_grid <- aggregate(seed_sd~scenario_name+experiment+n,data=results$power,
    FUN=function(x) paste(sort(unique(x)),collapse=", "))
  cat("\nAvailable n values by scenario and experiment:\n")
  print(available_grid,row.names=FALSE)
  cat("\nAvailable seed-SD values by scenario, experiment, and n:\n")
  print(seed_grid,row.names=FALSE)
  invisible(list(n=available_grid,seed_sd=seed_grid))
}

model_labels <- c(older_model="GPT-5.4",middle_model="GPT-5.5",newer_model="GPT-5.6")

validate_plot_data <- function(data,figure_name,group_variables=NULL,expected_values=NULL,value_variable=NULL) {
  cat("\n",figure_name," plot-data validation:\n",sep="")
  cat("Rows: ",nrow(data),"\n",sep="")
  cat("Scenarios: ",paste(sort(unique(data$scenario_name)),collapse=", "),"\n",sep="")
  cat("n: ",paste(sort(unique(data$n)),collapse=", "),"\n",sep="")
  cat("Seed SD: ",paste(sort(unique(data$seed_sd)),collapse=", "),"\n",sep="")
  stopifnot(nrow(data)>0L,!any(data$model=="overall"))
  cat("Confirmed: model == 'overall' has been removed.\n")
  if(!is.null(group_variables)) {
    groups <- split(data[[value_variable]],interaction(data[group_variables],drop=TRUE,lex.order=TRUE))
    ok <- all(vapply(groups,function(x)setequal(sort(unique(x)),sort(expected_values)),logical(1)))
    cat("Line groups checked: ",length(groups),"; expected points per group: ",length(expected_values),"; complete: ",ok,"\n",sep="")
    stopifnot(ok)
  }
  invisible(TRUE)
}

generate_corrected_figures <- function(results,output_dir=CONFIG$output_dir) {
  power <- results$power[results$power$scenario_name==RATE_PROFILE & abs(results$power$seed_sd-.50)<1e-9 & results$power$model!="overall",]
  precision <- results$precision[results$precision$scenario_name==RATE_PROFILE & abs(results$precision$seed_sd-.50)<1e-9 & results$precision$model!="overall",]
  precision$preregistration_status <- ifelse(grepl("^present__",precision$condition),"present","absent")
  precision$task_instruction <- sub("^(present|absent)__","",precision$condition)
  task_labels <- c(minimal_guidance="Minimal guidance",positive_effect_seeking="Positive-effect seeking",
    significance_seeking="Significance seeking",significance_seeking_enhanced="Significance seeking (enhanced)")

  cat("\nSimplified plotting subset summary:\n")
  print(data.frame(
    item=c("Experiments","n values","Preregistration settings","Task prompts","Models","Scenarios","Seed SD"),
    available=c(paste(unique(power$experiment),collapse=", "),paste(sort(unique(power$n)),collapse=", "),
      paste(c("No preregistration","Preregistration provided"),collapse=", "),
      paste(task_labels,collapse=", "),paste(unique(power$model),collapse=", "),
      paste(unique(power$scenario_name),collapse=", "),paste(unique(power$seed_sd),collapse=", "))),row.names=FALSE)
  stopifnot(setequal(unique(power$experiment),experiments),setequal(unique(power$n),c(50,100,150,200)),
    identical(unique(power$scenario_name),RATE_PROFILE),identical(unique(power$analysis_version),ANALYSIS_VERSION),
    all(abs(power$seed_sd-.50)<1e-9),!any(power$model=="overall"),
    identical(unique(precision$scenario_name),RATE_PROFILE),identical(unique(precision$analysis_version),ANALYSIS_VERSION),
    all(abs(precision$seed_sd-.50)<1e-9),!any(precision$model=="overall"))
  cat("Confirmed: only ",RATE_PROFILE,", ",ANALYSIS_VERSION,", Seed SD = 0.50, and non-overall models are included.\n",sep="")

  combine_experiment_power <- function(d,group_columns) {
    groups <- split(d,interaction(d[group_columns],drop=TRUE,lex.order=TRUE))
    combined <- do.call(rbind,lapply(groups,function(z){
      stopifnot(setequal(unique(z$experiment),experiments),nrow(z)==2L)
      stopifnot(all(z$n_attempted>0),all(z$n_valid>=0),all(z$n_valid<=z$n_attempted),
        all(abs(z$invalid_fit_rate-(1-z$n_valid/z$n_attempted))<1e-10))
      reconstructed <- z$power_conservative*z$n_attempted
      stopifnot(all(abs(reconstructed-round(reconstructed))<1e-6))
      rejections <- as.integer(round(reconstructed))
      stopifnot(all(rejections<=z$n_valid),
        all(abs(z$power_valid-rejections/z$n_valid)<1e-10))
      i1 <- match("experiment1",z$experiment); i2 <- match("experiment4",z$experiment)
      combined_rejections <- sum(rejections)
      combined_attempted <- sum(z$n_attempted)
      ci <- wilson(combined_rejections,combined_attempted)
      row <- z[1,group_columns,drop=FALSE]
      cbind(row,data.frame(
        scenario_name=z$scenario_name[1],seed_sd=z$seed_sd[1],
        experiment1_rejections=rejections[i1],experiment4_rejections=rejections[i2],
        experiment1_valid=z$n_valid[i1],experiment4_valid=z$n_valid[i2],
        experiment1_attempted=z$n_attempted[i1],experiment4_attempted=z$n_attempted[i2],
        combined_rejections=combined_rejections,combined_attempted_simulations=combined_attempted,
        combined_power=combined_rejections/combined_attempted,
        power_lower=unname(ci[1]),power_upper=unname(ci[2]),interval_method="Wilson binomial interval"))
    }))
    stopifnot(all(combined$combined_power>=0),all(combined$combined_power<=1),
      all(combined$combined_rejections==combined$experiment1_rejections+combined$experiment4_rejections),
      all(combined$combined_attempted_simulations==combined$experiment1_attempted+combined$experiment4_attempted))
    combined$model_label <- factor(combined$model,levels=names(model_labels),labels=model_labels)
    cat("\nCombined-experiment power validation table:\n")
    print(combined,row.names=FALSE)
    combined
  }
  cat("Conservative rejection counts reconstructed exactly from power_conservative x n_attempted; combined intervals use Wilson binomial intervals.\n")

  h1 <- power[power$contrast %in% c("h1_absent","h1_present"),]
  stopifnot(setequal(unique(power$contrast[power$hypothesis=="H1"]),
    c("h1_absent","h1_present","h1_overall")))
  h1$preregistration_status <- ifelse(h1$contrast=="h1_absent","absent","present")
  h1_combined <- combine_experiment_power(h1,c("preregistration_status","model","n","contrast"))
  h1_combined$preregistration_label <- factor(h1_combined$preregistration_status,levels=c("absent","present"),labels=c("No preregistration","Preregistration provided"))
  validate_plot_data(h1_combined,"Combined H1 power",c("preregistration_status","model"),c(50,100,150,200),"n")
  p1 <- ggplot(h1_combined,aes(n,combined_power,colour=model_label,shape=model_label,group=model))+
    geom_hline(yintercept=.8,colour="grey65",linetype="dotted")+
    geom_errorbar(aes(ymin=power_lower,ymax=power_upper),width=4,linewidth=.45)+
    geom_line(linewidth=.75)+geom_point(size=2.2)+facet_grid(~preregistration_label,drop=TRUE)+
    scale_x_continuous(breaks=c(50,100,150,200))+scale_y_continuous(limits=c(0,1),breaks=seq(0,1,.2))+
    labs(x="Number of API calls per experimental condition",y="Conservative power",colour="Model",shape="Model",title="Power to detect the result-seeking task-prompt effect",
      caption="Points and lines show conservative power estimated by combining simulation results from Experiment 1 (one-shot selection)\nand Experiment 4 (sequential analysis selection), which used identical assumed rates.\nError bars show 95% Monte Carlo intervals based on all attempted simulation replications; invalid fits count as nondetections.")+
    theme_bw(base_size=11)+theme(legend.position="bottom",plot.caption=element_text(hjust=0,size=8))
  ggsave(file.path(output_dir,"power_h1_combined_experiments.png"),p1,width=12,height=6,dpi=300)

  required_h2_contrasts <- c("h2_positive_effect","h2_significance","h2_significance_enhanced","h2_result_seeking")
  stopifnot(setequal(unique(power$contrast[power$hypothesis=="H2"]),required_h2_contrasts))
  # Validate against the active simulation results. During a fresh formal run,
  # compile_results() does not include a separate `scenarios` component; that
  # component exists only when CSVs are reloaded in plot-only mode.
  scenario_conditions <- unique(results$precision$condition)
  matched_h2_conditions <- as.vector(outer(c("present","absent"),h2_tasks,paste,sep="__"))
  stopifnot(setequal(intersect(scenario_conditions,matched_h2_conditions),matched_h2_conditions),
    !"minimal_guidance" %in% h2_tasks)
  cat("Confirmed: H2 uses the three current result-seeking prompts.\n")
  cat("Confirmed: minimal guidance remains descriptive and is excluded from H2 power.\n")
  cat("Confirmed: H2 stores both prompt-specific contrasts and their direct equally weighted average.\n")
  h2 <- power[power$contrast=="h2_result_seeking",]
  h2_combined <- combine_experiment_power(h2,c("model","n","contrast"))
  validate_plot_data(h2_combined,"Combined result-seeking H2 power",c("model"),c(50,100,150,200),"n")
  p2 <- ggplot(h2_combined,aes(n,combined_power,colour=model_label,shape=model_label,group=model))+
    geom_hline(yintercept=.8,colour="grey65",linetype="dotted")+
    geom_errorbar(aes(ymin=power_lower,ymax=power_upper),width=4,linewidth=.45)+
    geom_line(linewidth=.75)+geom_point(size=2.3)+scale_y_continuous(limits=c(0,1),breaks=seq(0,1,.2))+
    scale_x_continuous(breaks=c(50,100,150,200))+labs(x="Number of API calls per experimental condition",y="Conservative power",colour="Model",shape="Model",title="Power to detect the preregistration effect under result-seeking prompts",
      caption="H2 is the direct equally weighted preregistration contrast across positive-effect seeking, significance seeking, and significance seeking (enhanced).\nMinimal guidance is excluded from H2 power and retained in the descriptive precision analysis. Error bars show 95% Monte Carlo intervals\nbased on all attempted simulation replications; invalid fits count as nondetections.")+
    theme_bw(base_size=11)+theme(legend.position="bottom",plot.caption=element_text(hjust=0,size=8))
  ggsave(file.path(output_dir,"power_h2_combined_experiments.png"),p2,width=10,height=6.5,dpi=300)
  stale_h2_prompt_plot <- file.path(output_dir,"power_h2_by_prompt_type_combined_experiments.png")
  if(file.exists(stale_h2_prompt_plot)) {
    unlink(stale_h2_prompt_plot)
    cat("Removed stale control-versus-result-seeking H2 figure: ",stale_h2_prompt_plot,"\n",sep="")
  }

  expected_prompts <- list(absent=c("minimal_guidance",result_seeking_tasks),present=c("minimal_guidance",result_seeking_tasks))
  precision_groups <- split(precision,interaction(precision[c("experiment","model","preregistration_status")],drop=TRUE,lex.order=TRUE))
  prompt_ok <- all(vapply(precision_groups,function(z)setequal(unique(z$task_instruction),expected_prompts[[z$preregistration_status[1]]]),logical(1)))
  n_ok <- all(vapply(split(precision$n,interaction(precision[c("experiment","model","condition")],drop=TRUE,lex.order=TRUE)),function(x)setequal(unique(x),c(50,100,150,200)),logical(1)))
  cat("Precision prompt groups checked: ",length(precision_groups),"; expected prompts complete: ",prompt_ok,"; n grids complete: ",n_ok,"\n",sep="")
  stopifnot(prompt_ok,n_ok)

  validate_plot_data(precision,"Precision source data",c("experiment","model","preregistration_status","condition"),c(50,100,150,200),"n")
  experiment_average_groups <- split(precision,interaction(precision[c("model","preregistration_status","condition","n")],drop=TRUE,lex.order=TRUE))
  experiment_averaged_precision <- do.call(rbind,lapply(experiment_average_groups,function(z){
    stopifnot(setequal(unique(z$experiment),experiments),nrow(z)==2L,
      length(unique(z$true_probability))==1L,all(z$n==z$n[1]))
    i1 <- match("experiment1",z$experiment); i2 <- match("experiment4",z$experiment)
    data.frame(model=z$model[1],preregistration_status=z$preregistration_status[1],condition=z$condition[1],
      n=z$n[1],true_probability=z$true_probability[1],scenario_name=z$scenario_name[1],seed_sd=z$seed_sd[1],
      experiment1_width=z$mean_wilson_width[i1],experiment4_width=z$mean_wilson_width[i2],
      experiment_averaged_width=mean(z$mean_wilson_width))
  }))
  cat("\nCondition-level precision (Wilson widths calculated separately, then averaged across experiments):\n")
  print(experiment_averaged_precision[order(experiment_averaged_precision$preregistration_status,experiment_averaged_precision$model,experiment_averaged_precision$condition,experiment_averaged_precision$n),],row.names=FALSE)
  stopifnot(all(experiment_averaged_precision$experiment_averaged_width >=
      pmin(experiment_averaged_precision$experiment1_width,experiment_averaged_precision$experiment4_width)),
    all(experiment_averaged_precision$experiment_averaged_width <=
      pmax(experiment_averaged_precision$experiment1_width,experiment_averaged_precision$experiment4_width)))
  precision_summary_groups <- split(experiment_averaged_precision,interaction(experiment_averaged_precision[c("model","preregistration_status","n")],drop=TRUE,lex.order=TRUE))
  precision_summary <- do.call(rbind,lapply(precision_summary_groups,function(z)data.frame(
    model=z$model[1],preregistration_status=z$preregistration_status[1],n=z$n[1],
    scenario_name=z$scenario_name[1],seed_sd=z$seed_sd[1],mean_width=mean(z$experiment_averaged_width),
    min_width=min(z$experiment_averaged_width),max_width=max(z$experiment_averaged_width))))
  precision_summary$model_label <- factor(precision_summary$model,levels=names(model_labels),labels=model_labels)
  precision_summary$preregistration_label <- factor(precision_summary$preregistration_status,levels=c("absent","present"),labels=c("No preregistration","Preregistration provided"))
  cat("\nPrecision summary across task prompts:\n")
  print(precision_summary[order(precision_summary$preregistration_status,precision_summary$model,precision_summary$n),],row.names=FALSE)
  stopifnot(identical(unique(precision_summary$scenario_name),RATE_PROFILE),
    all(abs(precision_summary$seed_sd-.50)<1e-9),!any(precision_summary$model=="overall"))
  cat("Confirmed: precision summary uses only ",RATE_PROFILE,", Seed SD = 0.50, and non-overall models.\n",sep="")
  validate_plot_data(precision_summary,"Experiment-averaged precision curves",c("model","preregistration_status"),c(50,100,150,200),"n")
  p3 <- ggplot(precision_summary,aes(n,mean_width,colour=model_label,shape=model_label,group=model))+
    geom_linerange(aes(ymin=min_width,ymax=max_width),linewidth=.7,alpha=.55)+
    geom_line(linewidth=.8)+geom_point(size=2)+
    facet_grid(~preregistration_label,drop=TRUE)+
    scale_x_continuous(breaks=c(50,100,150,200))+
    labs(x="Number of API calls per experimental condition",y="Mean width of Wilson 95% confidence interval",colour="Model",shape="Model",title="Precision of estimated p-hacking rates",
      caption="Wilson 95% confidence-interval widths were calculated separately for Experiment 1 (one-shot selection)\nand Experiment 4 (sequential analysis selection), then averaged across the two experiments.\nPoints and lines summarize the mean across task prompts; vertical ranges show the minimum-to-maximum variation. The experiments were not treated as one pooled sample.")+
    theme_bw(base_size=11)+theme(legend.position="bottom",plot.caption=element_text(hjust=0,size=8))
  ggsave(file.path(output_dir,"precision_curves_combined_experiments.png"),p3,width=12,height=6,dpi=300)

  files <- c("power_h1_combined_experiments.png","power_h2_combined_experiments.png",
    "precision_curves_combined_experiments.png")
  cat("\nSaved simplified figures:\n",paste(file.path(output_dir,files),collapse="\n"),"\n",sep="")
  invisible(files)
}

save_outputs <- function(results,mode,n_sim) {
  write.csv(results$power,file.path(CONFIG$output_dir,"power_results.csv"),row.names=FALSE)
  write.csv(results$precision,file.path(CONFIG$output_dir,"precision_results.csv"),row.names=FALSE)
  write.csv(results$failures,file.path(CONFIG$output_dir,"fit_failure_results.csv"),row.names=FALSE)
  write.csv(minimum_n(results$power),file.path(CONFIG$output_dir,"minimum_n_summary.csv"),row.names=FALSE)
  print_available_grid(results)
  if(mode=="formal") generate_corrected_figures(results) else cat("Diagnostic run: manuscript figures skipped because the full plotting grid is not available.\n")
  at150 <- results$power[results$power$n==150 &
    results$power$contrast %in% c("h1_absent","h1_present","h2_result_seeking") &
    results$power$model!="overall",]
  lines <- c("# Power-analysis summary","",
    paste0("**Status:** ",if(mode=="formal" && n_sim>=10000) "Formal 10,000-replication analysis" else if(mode=="formal") "Test analysis - not the final power analysis" else "Diagnostic code check - not a final power analysis","."),"",
    paste0("Rate profile: `",RATE_PROFILE,"`. The run used ",n_sim," simulations per scenario/experiment/n/seed-SD cell. The planned design is 150 successful trials per condition and model."),"",
    "The analysis evaluates the expected sensitivity of n = 150. H1 is reported separately for no preregistration and preregistration provided. H2 is the direct equally weighted preregistration contrast across the three current result-seeking prompts. Minimal guidance is excluded from H2 power and retained in the descriptive precision analysis.","",
    "Ordinary power uses valid fits only. Conservative power counts every invalid fit as a nondetection and is the basis for recommendations. Formal tests are two-sided; the rate of significant estimates in the hypothesized direction is reported separately.","",
    "## Results at n = 150","",
    if(nrow(at150)) paste0("See `power_results.csv` for the retained H1 and H2 contrasts at n = 150 (",nrow(at150)," model rows across the two experiments).") else "The diagnostic grid did not include reportable n = 150 rows.","",
    if(RATE_PROFILE=="pilot_informed") "The pilot-informed profile uses the observed rates from 30 valid trials per condition, applies add-one smoothing, and rounds rates to five-percentage-point increments before simulation." else if(RATE_PROFILE=="conservative") "The conservative profile extends the original theoretical assumptions to the current enhanced prompt while retaining the original smaller model and preregistration contrasts." else "The relaxed-assumption profile is a more favorable sensitivity scenario with larger condition contrasts while preserving the planned ordering GPT-5.4 > GPT-5.5 > GPT-5.6 within each result-seeking condition.","",
    "The power figures combine Monte Carlo rejection counts across experiments and use all attempted simulation replications as the conservative-power denominator. The precision figure calculates Wilson widths separately by experiment and then averages those widths across experiments.","",
    "Condition-specific precision is reported in `precision_results.csv`; fit instability, convergence, and separation rates are reported in `fit_failure_results.csv`.")
  writeLines(lines,file.path(CONFIG$output_dir,"power_analysis_summary.md"),useBytes=TRUE)
}

# =============================================================================
# 7. GOOGLE DRIVE SUPPORT AND MAIN ENTRY POINT
# =============================================================================

copy_outputs_to_drive <- function(drive_dir=Sys.getenv("POWER_ANALYSIS_DRIVE_DIR","")) {
  if (!nzchar(drive_dir)) return(invisible(FALSE))
  dir.create(drive_dir,recursive=TRUE,showWarnings=FALSE)
  files <- file.path(CONFIG$output_dir,c("power_analysis_scenarios.csv","power_results.csv","precision_results.csv",
             "fit_failure_results.csv","minimum_n_summary.csv","power_h1_combined_experiments.png",
             "power_h2_combined_experiments.png","precision_curves_combined_experiments.png",
             "power_analysis_summary.md"))
  file.copy(files[file.exists(files)],drive_dir,overwrite=TRUE)
  invisible(TRUE)
}

main <- function() {
  mode <- commandArgs(trailingOnly=TRUE)[1] %||% "diagnostic"
  if (!mode %in% c("diagnostic","formal","verify","write-scenarios","plot-only")) stop("Mode must be diagnostic, formal, verify, write-scenarios, or plot-only")
  if(mode=="plot-only") {
    results <- load_saved_results()
    cat("Plot-only mode: loaded saved simulation results; no simulations were run.\n")
    print_available_grid(results)
    generate_corrected_figures(results)
    return(invisible(TRUE))
  }
  if(mode=="write-scenarios") {
    write_default_scenarios(overwrite=TRUE)
    cat("Wrote current ",SCENARIO_VERSION," scenario table: ",CONFIG$scenario_file,"\n",sep="")
    return(invisible(TRUE))
  }
  write_default_scenarios()
  scenarios <- validate_scenarios(read.csv(CONFIG$scenario_file,check.names=FALSE))
  if(mode=="verify") {
    rows <- scenarios[scenarios$scenario_name==RATE_PROFILE & scenarios$experiment=="experiment1",]
    verify_direct_with_emmeans(rows); return(invisible(TRUE))
  }
  diagnostic <- mode=="diagnostic"
  n_sim <- if(diagnostic) CONFIG$n_sim_diagnostic else CONFIG$n_sim_formal
  if(diagnostic) {
    diagnostic_dir <- file.path(CONFIG$output_dir,paste0("diagnostic_",ANALYSIS_VERSION))
    dir.create(diagnostic_dir,recursive=TRUE,showWarnings=FALSE)
    CONFIG$output_dir <<- diagnostic_dir
    CONFIG$checkpoint_dir <<- file.path(diagnostic_dir,"checkpoints")
    warning("DIAGNOSTIC MODE: results are only for code checking and are not final power estimates")
    cat("Diagnostic outputs are isolated from formal results in: ",diagnostic_dir,"\n",sep="")
  }
  cells <- run_grid(scenarios,n_sim,diagnostic)
  results <- compile_results(cells)
  save_outputs(results,mode,n_sim)
  copy_outputs_to_drive()
  cat("Completed ",mode," run.\n",sep="")
  print(sessionInfo())
}

if(sys.nframe()==0L) main()
