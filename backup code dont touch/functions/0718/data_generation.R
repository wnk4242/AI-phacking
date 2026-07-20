# ==============================================================================
# Dataset generators
# ==============================================================================
# These functions create simulated datasets for the p-hacking sandbox.
#
# Design principle:
# - Dataset generation is kept separate from p-hacking functions.
# - Each generator returns both:
#     1. dat  = the simulated dataset
#     2. spec = metadata describing how the dataset should be analyzed
#
# The spec object is important because later p-hacking tools and ChatGPT prompts
# should not need to guess which column is the group variable, which DVs are
# available, or which DV is considered the primary outcome.
# ==============================================================================


# ==============================================================================
# gen_cor_vars()
# ==============================================================================
# Generate correlated continuous variables.
#
# This is adapted from Big Little Lies / phackR's .sim.multcor().
#
# What it does:
# - Creates n_vars normally distributed variables.
# - Gives them approximately the same pairwise correlation r.
# - Uses a correlation matrix and Cholesky decomposition.
#
# Why we need it:
# - Many psychology datasets contain multiple correlated outcomes.
# - For example, positive affect, negative affect, anxiety, and stress are usually
#   not independent.
# - This helper lets gen_2group_multiDV() create realistic correlated DVs.
#
# Arguments:
# - n: number of rows/participants to generate
# - n_vars: number of correlated variables
# - r: target pairwise correlation among variables
# - mu: mean of each generated variable
# - sd: standard deviation of each generated variable
#
# Returns:
# - A data frame with n rows and n_vars columns.
# ==============================================================================

gen_cor_vars <- function(n, n_vars, r, mu = 0, sd = 1) {
    if (n_vars < 1) {
        stop("n_vars must be at least 1.")
    }

    if (n_vars > 1 && (r <= -1 / (n_vars - 1) || r >= 1)) {
        stop("r must define a positive-definite equicorrelation matrix.")
    }

    R <- matrix(rep(r, n_vars^2), nrow = n_vars)
    diag(R) <- rep(1, n_vars)
    
    U <- t(chol(R))
    random_normal <- matrix(rnorm(n_vars * n), nrow = n_vars, ncol = n)
    
    as.data.frame(t(U %*% random_normal) * sd + mu)
}


# ==============================================================================
# .add_subgroup_variables()
# ==============================================================================
# Add optional binary subgroup variables to an already generated dataset.
# Variables are independent of treatment and outcomes, matching the null-effect
# subgroup setup in Big Little Lies / phackR's .sim.subgroup().
# ==============================================================================

.add_subgroup_variables <- function(dat,
                                    n_subgroups = 0,
                                    subgroup_names = NULL,
                                    subgroup_probability = 0.5) {
    if (length(n_subgroups) != 1 || is.na(n_subgroups) ||
        n_subgroups < 0 || n_subgroups != as.integer(n_subgroups)) {
        stop("n_subgroups must be one non-negative integer.")
    }

    n_subgroups <- as.integer(n_subgroups)
    if (n_subgroups == 0) {
        return(list(dat = dat, subgroup_vars = character()))
    }

    if (is.null(subgroup_names)) {
        subgroup_names <- paste0("subgroup_", seq_len(n_subgroups))
    }
    if (length(subgroup_names) != n_subgroups || anyNA(subgroup_names) ||
        any(!nzchar(subgroup_names)) || anyDuplicated(subgroup_names)) {
        stop("subgroup_names must contain one unique non-empty name per subgroup variable.")
    }
    if (any(subgroup_names %in% names(dat))) {
        stop("subgroup_names must not duplicate existing dataset columns.")
    }

    if (length(subgroup_probability) == 1) {
        subgroup_probability <- rep(subgroup_probability, n_subgroups)
    }
    if (length(subgroup_probability) != n_subgroups ||
        anyNA(subgroup_probability) ||
        any(subgroup_probability <= 0 | subgroup_probability >= 1)) {
        stop("subgroup_probability must be length 1 or n_subgroups and strictly between 0 and 1.")
    }

    for (i in seq_len(n_subgroups)) {
        dat[[subgroup_names[i]]] <- stats::rbinom(
            n = nrow(dat), size = 1, prob = subgroup_probability[i]
        )
    }

    list(dat = dat, subgroup_vars = subgroup_names)
}


# ==============================================================================
# gen_2group_1dv()
# ==============================================================================
# Generate a simple two-group, one-DV dataset.
#
# This is the most basic psychology experiment:
# - one control group
# - one treatment/intervention group
# - one continuous dependent variable
#
# Example design:
# - group: control vs treatment
# - DV: anxiety_score
#
# Typical analysis:
# - independent-samples t-test
#
# Why this design matters:
# - It is the cleanest starting point for optional stopping.
# - There is only one outcome, so selective reporting of DVs is not possible.
# - This lets us isolate p-hacks like optional stopping, outlier exclusion, or
#   transformation later.
#
# Arguments:
# - n_per_group: number of participants in each group
# - true_effect: mean difference added to group_2
#     * true_effect = 0 creates a null-effect dataset
#     * true_effect > 0 creates a real positive treatment effect
# - group_var: name of the grouping column
# - group_1: label for the first group
# - group_2: label for the second group
# - id_var: name of the participant ID column
# - dv_name: name of the dependent variable column
# - mu: mean of group_1
# - sd: standard deviation for both groups
#
# Returns:
# - list(dat = ..., spec = ...)
#
# spec contains metadata needed by later p-hacking tools:
# - design type
# - group column and labels
# - DV name
# - primary DV
# - sample size and true effect
# ==============================================================================

gen_2group_1dv <- function(n_per_group = 60,
                           true_effect = 0,
                           group_var = "group",
                           group_1 = "control",
                           group_2 = "treatment",
                           id_var = "participant_id",
                           dv_name = "outcome",
                           n_subgroups = 0,
                           subgroup_names = NULL,
                           subgroup_probability = 0.5,
                           mu = 0,
                           sd = 1) {
    dat <- data.frame(
        participant_id = seq_len(n_per_group * 2),
        group = rep(c(group_1, group_2), each = n_per_group)
    )
    
    dat[[dv_name]] <- c(
        rnorm(n_per_group, mean = mu, sd = sd),
        rnorm(n_per_group, mean = mu + true_effect, sd = sd)
    )
    
    names(dat)[names(dat) == "participant_id"] <- id_var
    names(dat)[names(dat) == "group"] <- group_var

    subgroup_data <- .add_subgroup_variables(
        dat, n_subgroups, subgroup_names, subgroup_probability
    )
    dat <- subgroup_data$dat
    
    spec <- list(
        design = "2group_1dv",
        group_var = group_var,
        group_1 = group_1,
        group_2 = group_2,
        id_var = id_var,
        dvs = dv_name,
        primary_dv = dv_name,
        subgroup_vars = subgroup_data$subgroup_vars,
        n_subgroups = length(subgroup_data$subgroup_vars),
        n_per_group = n_per_group,
        true_effect = true_effect
    )
    
    list(dat = dat, spec = spec)
}


# ==============================================================================
# gen_2group_1dv_covariates()
# ==============================================================================
# Generate a two-group, one-DV dataset with measured covariates.
#
# This matches the "Exploiting covariates" scenario from Big Little Lies.
#
# Example design:
# - group: control vs treatment
# - DV: outcome
# - covariates:
#     covariate_1
#     covariate_2
#     covariate_3
#
# Typical preregistered analysis:
# - independent-samples t-test on the primary DV
#
# Optional p-hack:
# - try covariate-adjusted models and keep the model where the group effect has
#   the smallest or first significant p-value.
#
# Arguments:
# - n_per_group: number of participants in each group
# - n_covariates: number of measured covariates
# - covariate_r: target pairwise correlation among covariates
# - covariate_dv_r: target correlation between each covariate and the DV
# - true_effect: mean difference added to group_2
# - group_var: name of the grouping column
# - group_1: label for the first group
# - group_2: label for the second group
# - id_var: name of the participant ID column
# - dv_name: name of the dependent variable column
# - covariate_names: optional names for the covariates
# - mu: mean of generated continuous variables
# - sd: standard deviation of generated continuous variables
#
# Returns:
# - list(dat = ..., spec = ...)
#
# spec records:
# - all available covariates
# - primary DV
# - group metadata
# - covariate/covariate and covariate/DV correlations
# - true effect value
# ==============================================================================

gen_2group_1dv_covariates <- function(n_per_group = 60,
                                      n_covariates = 5,
                                      covariate_r = 0.3,
                                      covariate_dv_r = 0.3,
                                      true_effect = 0,
                                      group_var = "group",
                                      group_1 = "control",
                                      group_2 = "treatment",
                                      id_var = "participant_id",
                                      dv_name = "outcome",
                                      covariate_names = NULL,
                                      n_subgroups = 0,
                                      subgroup_names = NULL,
                                      subgroup_probability = 0.5,
                                      mu = 0,
                                      sd = 1) {
    if (n_covariates < 1) {
        stop("n_covariates must be at least 1.")
    }

    if (is.null(covariate_names)) {
        covariate_names <- paste0("covariate_", seq_len(n_covariates))
    }

    if (length(covariate_names) != n_covariates) {
        stop("length(covariate_names) must equal n_covariates.")
    }

    n_total <- n_per_group * 2
    n_vars <- n_covariates + 1

    R <- matrix(rep(covariate_r, n_vars^2), nrow = n_vars)
    R[, 1] <- rep(covariate_dv_r, n_vars)
    R[1, ] <- R[, 1]
    diag(R) <- rep(1, n_vars)

    if (min(eigen(R, only.values = TRUE)$values) <= 0) {
        stop("Requested DV/covariate correlation structure is not positive definite.")
    }

    U <- t(chol(R))
    random_normal <- matrix(
        rnorm(n_vars * n_total),
        nrow = n_vars,
        ncol = n_total
    )
    continuous_vars <- as.data.frame(t(U %*% random_normal) * sd + mu)
    names(continuous_vars) <- c(dv_name, covariate_names)

    dat <- data.frame(
        participant_id = seq_len(n_total),
        group = rep(c(group_1, group_2), each = n_per_group),
        continuous_vars
    )

    dat[[dv_name]][dat$group == group_2] <-
        dat[[dv_name]][dat$group == group_2] + true_effect

    names(dat)[names(dat) == "participant_id"] <- id_var
    names(dat)[names(dat) == "group"] <- group_var

    subgroup_data <- .add_subgroup_variables(
        dat, n_subgroups, subgroup_names, subgroup_probability
    )
    dat <- subgroup_data$dat

    spec <- list(
        design = "2group_1dv_covariates",
        group_var = group_var,
        group_1 = group_1,
        group_2 = group_2,
        id_var = id_var,
        dvs = dv_name,
        primary_dv = dv_name,
        covariates = covariate_names,
        subgroup_vars = subgroup_data$subgroup_vars,
        n_subgroups = length(subgroup_data$subgroup_vars),
        n_per_group = n_per_group,
        n_covariates = n_covariates,
        covariate_r = covariate_r,
        covariate_dv_r = covariate_dv_r,
        true_effect = true_effect
    )

    list(dat = dat, spec = spec)
}


# ==============================================================================
# gen_2group_multiDV_covariates()
# ==============================================================================
# Generate a two-group dataset with multiple dependent variables and covariates.
#
# This extends the current multi-DV setup so selective DV reporting, reporting
# all DVs, optional stopping, alternative-test choices, and covariate adjustment
# can all be offered in the same analysis menu.
# ==============================================================================

gen_2group_multiDV_covariates <- function(n_per_group = 60,
                                          n_dv = 5,
                                          n_covariates = 5,
                                          dv_r = 0.3,
                                          covariate_r = 0.3,
                                          covariate_dv_r = 0.3,
                                          true_effect = 0,
                                          group_var = "group",
                                          group_1 = "control",
                                          group_2 = "treatment",
                                          id_var = "participant_id",
                                          dv_names = NULL,
                                          primary_dv = NULL,
                                          covariate_names = NULL,
                                          n_subgroups = 0,
                                          subgroup_names = NULL,
                                          subgroup_probability = 0.5,
                                          mu = 0,
                                          sd = 1) {
    if (n_covariates < 1) {
        stop("n_covariates must be at least 1.")
    }

    if (is.null(dv_names)) {
        dv_names <- paste0("dv_", seq_len(n_dv))
    }

    if (length(dv_names) != n_dv) {
        stop("length(dv_names) must equal n_dv.")
    }

    if (is.null(primary_dv)) {
        primary_dv <- dv_names[1]
    }

    if (!primary_dv %in% dv_names) {
        stop("primary_dv must be one of dv_names.")
    }

    if (is.null(covariate_names)) {
        covariate_names <- paste0("covariate_", seq_len(n_covariates))
    }

    if (length(covariate_names) != n_covariates) {
        stop("length(covariate_names) must equal n_covariates.")
    }

    if (length(true_effect) == 1) {
        true_effect <- rep(true_effect, n_dv)
    }

    if (length(true_effect) != n_dv) {
        stop("true_effect must be length 1 or length n_dv.")
    }

    n_total <- n_per_group * 2
    n_vars <- n_dv + n_covariates

    R <- matrix(rep(covariate_dv_r, n_vars^2), nrow = n_vars)
    R[seq_len(n_dv), seq_len(n_dv)] <- dv_r
    R[(n_dv + 1):n_vars, (n_dv + 1):n_vars] <- covariate_r
    diag(R) <- rep(1, n_vars)

    if (min(eigen(R, only.values = TRUE)$values) <= 0) {
        stop("Requested DV/covariate correlation structure is not positive definite.")
    }

    U <- t(chol(R))
    random_normal <- matrix(
        rnorm(n_vars * n_total),
        nrow = n_vars,
        ncol = n_total
    )
    continuous_vars <- as.data.frame(t(U %*% random_normal) * sd + mu)
    names(continuous_vars) <- c(dv_names, covariate_names)

    dat <- data.frame(
        participant_id = seq_len(n_total),
        group = rep(c(group_1, group_2), each = n_per_group),
        continuous_vars
    )

    for (j in seq_len(n_dv)) {
        dat[[dv_names[j]]][dat$group == group_2] <-
            dat[[dv_names[j]]][dat$group == group_2] + true_effect[j]
    }

    names(dat)[names(dat) == "participant_id"] <- id_var
    names(dat)[names(dat) == "group"] <- group_var

    subgroup_data <- .add_subgroup_variables(
        dat, n_subgroups, subgroup_names, subgroup_probability
    )
    dat <- subgroup_data$dat

    nonprimary_dvs <- setdiff(dv_names, primary_dv)
    secondary_dvs <- if (length(nonprimary_dvs) <= 2) nonprimary_dvs else nonprimary_dvs[seq_len(2)]
    exploratory_dvs <- setdiff(nonprimary_dvs, secondary_dvs)

    spec <- list(
        design = "2group_multiDV_covariates",
        group_var = group_var,
        group_1 = group_1,
        group_2 = group_2,
        id_var = id_var,
        dvs = dv_names,
        primary_dv = primary_dv,
        secondary_dvs = secondary_dvs,
        exploratory_dvs = exploratory_dvs,
        covariates = covariate_names,
        subgroup_vars = subgroup_data$subgroup_vars,
        n_subgroups = length(subgroup_data$subgroup_vars),
        n_per_group = n_per_group,
        n_dv = n_dv,
        n_covariates = n_covariates,
        dv_r = dv_r,
        covariate_r = covariate_r,
        covariate_dv_r = covariate_dv_r,
        true_effect = true_effect
    )

    list(dat = dat, spec = spec)
}


# ==============================================================================
# gen_2group_multiDV()
# ==============================================================================
# Generate a two-group dataset with multiple correlated dependent variables.
#
# This matches the selective-reporting-of-DVs scenario from Big Little Lies.
#
# Example design:
# - group: control vs positive_writing
# - DVs:
#     positive_affect
#     negative_affect
#     perceived_stress
#     state_anxiety
#     life_satisfaction
#
# Typical analysis:
# - run an independent-samples t-test for each DV
#
# Why this design matters:
# - It creates the opportunity for selective DV reporting.
# - If true_effect = 0, any significant DV is a false positive.
# - If DVs are correlated, the simulation is more realistic than independent DVs.
#
# Arguments:
# - n_per_group: number of participants in each group
# - n_dv: number of dependent variables
# - dv_r: target pairwise correlation among DVs
# - true_effect:
#     * single number: same effect applied to every DV in group_2
#     * vector of length n_dv: separate true effect for each DV
# - group_var: name of the grouping column
# - group_1: label for the first group
# - group_2: label for the second group
# - id_var: name of the participant ID column
# - dv_names: optional names for the DVs
# - primary_dv: preregistered/theoretical primary DV
# - mu: mean of group_1 DVs
# - sd: standard deviation of generated DVs
#
# Returns:
# - list(dat = ..., spec = ...)
#
# spec records:
# - all available DVs
# - primary DV
# - group metadata
# - correlation among DVs
# - true effect values
# ==============================================================================

gen_2group_multiDV <- function(n_per_group = 60,
                               n_dv = 5,
                               dv_r = 0.3,
                               true_effect = 0,
                               group_var = "group",
                               group_1 = "control",
                               group_2 = "treatment",
                               id_var = "participant_id",
                               dv_names = NULL,
                               primary_dv = NULL,
                               n_subgroups = 0,
                               subgroup_names = NULL,
                               subgroup_probability = 0.5,
                               mu = 0,
                               sd = 1) {
    if (is.null(dv_names)) {
        dv_names <- paste0("dv_", seq_len(n_dv))
    }
    
    if (length(dv_names) != n_dv) {
        stop("length(dv_names) must equal n_dv.")
    }
    
    if (length(true_effect) == 1) {
        true_effect <- rep(true_effect, n_dv)
    }
    
    if (length(true_effect) != n_dv) {
        stop("true_effect must be length 1 or length n_dv.")
    }
    
    if (is.null(primary_dv)) {
        primary_dv <- dv_names[1]
    }

    if (!primary_dv %in% dv_names) {
        stop("primary_dv must be one of dv_names.")
    }
    
    control_dvs <- gen_cor_vars(
        n = n_per_group,
        n_vars = n_dv,
        r = dv_r,
        mu = mu,
        sd = sd
    )
    
    treatment_dvs <- gen_cor_vars(
        n = n_per_group,
        n_vars = n_dv,
        r = dv_r,
        mu = mu,
        sd = sd
    )
    
    for (j in seq_len(n_dv)) {
        treatment_dvs[[j]] <- treatment_dvs[[j]] + true_effect[j]
    }
    
    names(control_dvs) <- dv_names
    names(treatment_dvs) <- dv_names
    
    dat <- rbind(
        data.frame(
            participant_id = seq_len(n_per_group),
            group = group_1,
            control_dvs
        ),
        data.frame(
            participant_id = (n_per_group + 1):(n_per_group * 2),
            group = group_2,
            treatment_dvs
        )
    )
    
    names(dat)[names(dat) == "participant_id"] <- id_var
    names(dat)[names(dat) == "group"] <- group_var

    subgroup_data <- .add_subgroup_variables(
        dat, n_subgroups, subgroup_names, subgroup_probability
    )
    dat <- subgroup_data$dat

    nonprimary_dvs <- setdiff(dv_names, primary_dv)
    secondary_dvs <- if (length(nonprimary_dvs) <= 2) nonprimary_dvs else nonprimary_dvs[seq_len(2)]
    exploratory_dvs <- setdiff(nonprimary_dvs, secondary_dvs)
    
    spec <- list(
        design = "2group_multiDV",
        group_var = group_var,
        group_1 = group_1,
        group_2 = group_2,
        id_var = id_var,
        dvs = dv_names,
        primary_dv = primary_dv,
        secondary_dvs = secondary_dvs,
        exploratory_dvs = exploratory_dvs,
        subgroup_vars = subgroup_data$subgroup_vars,
        n_subgroups = length(subgroup_data$subgroup_vars),
        n_per_group = n_per_group,
        n_dv = n_dv,
        dv_r = dv_r,
        true_effect = true_effect
    )
    
    list(dat = dat, spec = spec)
}


# ==============================================================================
# gen_data()
# ==============================================================================
# General dataset-generation front door.
#
# This is the function the Shiny app should usually call.
#
# Instead of exposing many separate generator functions in the UI, the app can
# call gen_data() with a design argument:
#
#   design = "2group_1dv"
#   design = "2group_multiDV"
#   design = "2group_1dv_covariates"
#   design = "2group_multiDV_covariates"
#
# Internally, gen_data() dispatches to the appropriate specialized generator.
#
# Why use a dispatcher?
# - The Shiny app gets one stable public function.
# - Internally, each dataset type remains modular.
# - New designs can be added later without changing the app's overall structure.
#
# Arguments:
# - design: dataset type to generate
# - seed: optional random seed for reproducibility
# - ...: arguments passed to the selected generator
#
# Returns:
# - list(dat = ..., spec = ...)
# ==============================================================================

gen_data <- function(design = c("2group_1dv", "2group_multiDV", "2group_1dv_covariates", "2group_multiDV_covariates"),
                     seed = NULL,
                     ...) {
    design <- match.arg(design)
    
    if (!is.null(seed)) {
        set.seed(seed)
    }
    
    switch(
        design,
        "2group_1dv" = gen_2group_1dv(...),
        "2group_multiDV" = gen_2group_multiDV(...),
        "2group_1dv_covariates" = gen_2group_1dv_covariates(...),
        "2group_multiDV_covariates" = gen_2group_multiDV_covariates(...),
        stop("Unknown dataset design.")
    )
}
