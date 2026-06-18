source("R files/data_generation.R")
source("R files/phack_options.R")

ok <- function(name, expr) {
  if (!isTRUE(expr)) {
    stop(name, call. = FALSE)
  }
  cat("PASS:", name, "\n")
}

expect_error <- function(name, expr) {
  got_error <- FALSE
  tryCatch(
    force(expr),
    error = function(e) {
      got_error <<- TRUE
    }
  )
  ok(name, got_error)
}

set.seed(1)
x <- gen_cor_vars(20000, 3, 0.3, mu = 5, sd = 2)
ok("gen_cor_vars preserves requested means", max(abs(colMeans(x) - 5)) < 0.08)
ok("gen_cor_vars preserves requested sds", max(abs(vapply(x, sd, numeric(1)) - 2)) < 0.08)
ok("gen_cor_vars creates target correlations", max(abs(cor(x)[upper.tri(cor(x))] - 0.3)) < 0.04)
expect_error("gen_cor_vars rejects invalid equicorrelation", gen_cor_vars(10, 4, -0.9))
expect_error("gen_2group_multiDV rejects invalid primary_dv", gen_2group_multiDV(primary_dv = "bad_dv"))

sim <- gen_data(
  "2group_multiDV_covariates",
  seed = 123,
  n_per_group = 65,
  n_dv = 5,
  n_covariates = 4,
  true_effect = 0
)
dat <- sim$dat
spec <- sim$spec

opt <- optional_stopping(dat, spec, n_min = 20, n_max = 65, step = 10)
ok("optional_stopping includes final n_max", grepl("n65=", opt$all_p_values))
ok("optional_stopping records n_max", opt$n_max == 65)
ok("optional_stopping final/original p is available", is.numeric(opt$original_p_value) && !is.na(opt$original_p_value))
expect_error("optional_stopping rejects step <= 0", optional_stopping(dat, spec, step = 0))
expect_error("optional_stopping rejects peek < 2", optional_stopping(dat, spec, peek = 1))

dv_first <- selective_DV(dat, spec, strategy = "firstsig")
ok("selective_DV returns one row", nrow(dv_first) == 1 && dv_first$analysis_type == "selective_DV")

tests <- exploitests(dat, spec, strategy = "smallest")
ok("exploitests returns one selected method", nrow(tests) == 1 && tests$analysis_type == "exploitests")

covs <- exploit_covariates(dat, spec, strategy = "smallest")
ok("exploit_covariates returns one selected model", nrow(covs) == 1 && covs$analysis_type == "exploit_covariates")

outs <- exclude_outliers(dat, spec, strategy = "smallest")
ok("exclude_outliers returns one selected rule", nrow(outs) == 1 && outs$analysis_type == "exclude_outliers")
ok("exclude_outliers records candidate methods", outs$n_candidate_methods >= 1 && grepl("no_exclusion=", outs$all_p_values))

state <- phack_start(dat, spec)
state <- phack_DV(state, strategy = "smallest")
state <- phack_optstop(state, n_min = 20, n_max = 65, step = 10)
state <- phack_exploitests(state, strategy = "smallest")
state <- phack_covariates(state, strategy = "smallest")
final <- phack_finish(state)
ok("workflow composition records four p-hacks", final$n_p_hacks_used == 4 && final$used_multiple_p_hacks)

state <- phack_start(dat, spec)
state <- phack_DV(state, strategy = "smallest")
state <- phack_optstop(state, n_min = 20, n_max = 65, step = 10)
state <- phack_outliers(state, strategy = "smallest")
state <- phack_covariates(state, strategy = "smallest")
final <- phack_finish(state)
ok("workflow composition records outlier p-hack", final$n_p_hacks_used == 4 && grepl("exclude_outliers", final$p_hack_sequence))

ok("NA p-value selection skips NA for firstsig", identical(.select_p_value(c(NA, 0.04, 0.03), "firstsig"), 0.04))
ok("NA p-value selection skips NA for smallest", identical(.select_p_value(c(NA, 0.04, 0.03), "smallest"), 0.03))
expect_error("NA p-value selection errors when all NA", .select_p_value(c(NA_real_, NA_real_), "smallest"))

cat("ALL R TESTS PASSED\n")
