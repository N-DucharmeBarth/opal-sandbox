# Needs part C (`301-profiles-mcmc`): before it, functions of the first table are refused too.
# Topic 12: the gate (design section 3).

# The two tables of the design. A row that moves (#302 to #312) moves here.
s301_works <- c(
  "opal_build", "opal_rtmb", "opal_update", "opal_save", "opal_read", "opal_clear_cache",
  "validate_opal_obj",
  "opal_fit", "opal_attach_fit", "opal_phases", "opal_phase_records", "opal_check",
  "opal_diagnose", "opal_report", "opal_derived", "get_bounds", "check_estimability",
  "opal_estimates", "opal_data_weights", "opal_compare", "init_from",
  "opal_profile", "plot_opal_profile", "opal_jitter", "opal_multistart", "opal_grid",
  "opal_grid_mcmc", "opal_grid_draws", "opal_mcmc", "opal_attach_mcmc")

s301_refused <- c(
  "opal_catchability", "opal_posterior",
  "opal_project", "project_dynamics", "project_rec_devs", "project_selectivity",
  "get_cor_pairs", "get_par_table", "opal_par_index",
  "plot_biomass_spawning", "plot_catch", "plot_cpue", "plot_hrate", "plot_initial_numbers",
  "plot_natural_mortality", "plot_recruitment",
  "opal_osa", "plot_osa_residuals", "plot_osa_sdnr", "opal_msy", "plot_composition",
  "plot_prior_posterior",
  "opal_bias_adjust", "methot_taylor_ramp",
  "opal_set_prior_lambda", "opal_from_fit", "opal_as_tmbfit")

# Functions for the class `opal_fit` of 0.2.0. The table names the class only (README, point 9).
s301_old_class <- c(
  "opal_fit_compatibility", "opal_fit_object", "opal_fit_report", "rebuild_opal_object",
  "save_opal_fit", "read_opal_fit", "update_opal_fit", "validate_opal_fit")

# Exports that take neither an object nor its runtime.
s301_no_object <- c(
  # Data, configuration and verbs.
  "opal_data", "opal_units", "opal_config", "opal_setup", "opal_obj", "opal_from_legacy", "biology",
  "form", "initial_state", "move", "parameter_values", "partition", "priors", "process_error",
  "recruitment", "setting", "spawning", "timing", "vary", "by_blocks", "by_devs", "by_mirror",
  "by_partitions", "by_seasons",
  # Functions of 0.2.0's model on numbers and lists.
  "cmb", "convert_rtmb_selex_to_ss3", "convert_ss3_selex_to_rtmb", "do_dynamics",
  "double_richards_natural", "evaluate_priors", "get_bias_adj_vector", "get_cpue_like", "get_data",
  "get_growth", "get_harvest_rate", "get_initial_numbers", "get_lambdas", "get_length_like",
  "get_map", "get_maturity_at_age", "get_parameters", "get_pla", "get_priors", "get_recruitment",
  "get_recruitment_prior", "get_sd_at_age", "get_selectivity", "get_weight_at_length",
  "get_weight_like", "opal_model", "opal_globals", "posfun", "prep_lf_data", "prep_wf_data",
  "rebin_counts", "rebin_matrix", "resolve_bio_vector", "sel_double_normal",
  "sel_double_richards", "sel_length", "sel_logistic", "check_bounds",
  "opaka_quickstart_inputs", "opal_example_inputs")

test_that("every export has a place in the two tables, or takes no object (section 3)", {
  exports <- getNamespaceExports("opal")
  known <- c(s301_works, s301_refused, s301_old_class, s301_no_object)
  # A new function that takes an object has to be put into one of the tables.
  expect_identical(sort(setdiff(exports, known)), character())
  expect_identical(anyDuplicated(known), 0L)
})

s301_gate_fit <- function() {
  cfg <- s301_config(value = 1.3, sd = 0.1, estimate = c("B0", "catchability"))
  cfg <- s301_lognormal(s301_lognormal(cfg, "B0", 5000, 0.1), "catchability", 2, 0.1)
  x <- s301_quiet(opal_check(s301_fit(cfg)))
  set.seed(1)
  draws <- array(c(rnorm(40, log(5000), 0.1), rnorm(40, 0.48, 0.07)), c(20, 2, 2),
                 list(NULL, NULL, c("log_B0", "log_cpue_q")))[, , names(x$fit$opt$par)]
  s301_quiet(opal_attach_mcmc(x, draws, check = FALSE))
}

s301_expect_refused <- function(expr, fn) {
  error <- tryCatch({ s301_quiet(force(expr)); NULL }, error = identity)
  expect_s3_class(error, "opal_engine_unsupported")
  if (!inherits(error, "opal_engine_unsupported")) return(invisible())
  expect_identical(error$fn, fn, info = fn)
  expect_identical(error$engine, "event_walk", info = fn)
  expect_match(conditionMessage(error), fn, fixed = TRUE)
  expect_match(conditionMessage(error), "engine = \"0.2.0\"", fixed = TRUE)
}

test_that("each function of the second table stops on an object (section 3)", {
  x <- s301_gate_fit()
  extra <- list(opal_par_index = list("log_B0"), opal_msy = list(fleet_weights = 1),
                opal_set_prior_lambda = list("log_B0", 0.5), opal_project = list("mcmc"))
  for (fn in s301_refused) {
    # `opal_msy()` has a default that reads `x$data`: the gate has to come first.
    s301_expect_refused(do.call(getExportedValue("opal", fn), c(list(x), extra[[fn]])), fn)
  }
})

test_that("each function of the second table that takes a runtime stops on one (section 3)", {
  x <- s301_gate_fit()
  for (fresh in c(TRUE, FALSE)) {
    r <- opal_rtmb(x, fresh = fresh)
    s301_expect_refused(get_cor_pairs(r), "get_cor_pairs")
    s301_expect_refused(get_par_table(r, x[["parameters"]], x[["map"]]), "get_par_table")
    s301_expect_refused(plot_biomass_spawning(list(), r), "plot_biomass_spawning")
    s301_expect_refused(plot_catch(list(), r), "plot_catch")
    s301_expect_refused(plot_cpue(list(), r), "plot_cpue")
    s301_expect_refused(plot_hrate(list(), r), "plot_hrate")
    s301_expect_refused(plot_initial_numbers(list(), r), "plot_initial_numbers")
    s301_expect_refused(plot_natural_mortality(list(), r), "plot_natural_mortality")
    s301_expect_refused(plot_recruitment(list(), r), "plot_recruitment")
    s301_expect_refused(project_dynamics(list(), r), "project_dynamics")
    s301_expect_refused(project_rec_devs(list(), r), "project_rec_devs")
    s301_expect_refused(project_selectivity(list(), r), "project_selectivity")
  }
})

test_that("a list of objects with a new one in it is refused too (section 3)", {
  x <- s301_gate_fit()
  s301_expect_refused(plot_biomass_spawning(list(x, x)), "plot_biomass_spawning")
  s301_expect_refused(plot_cpue(list(x, x)), "plot_cpue")
  s301_expect_refused(plot_recruitment(list(x, x)), "plot_recruitment")
})

test_that("the functions of the old class do not take a new object (section 3)", {
  x <- s301_gate_fit()
  for (fn in setdiff(s301_old_class, "read_opal_fit")) {
    file <- if (fn == "save_opal_fit") list(withr::local_tempfile(fileext = ".rds"))
    s301_expect_refused(do.call(getExportedValue("opal", fn), c(list(x), file)), fn)
  }
})

test_that("each function of the first table works, on the object and its runtime (section 3)", {
  x <- s301_gate_fit()
  cfg <- x[["config"]]
  r <- opal_rtmb(x, fresh = TRUE)
  file <- withr::local_tempfile(fileext = ".rds")
  profiled <- s301_quiet(opal_profile(x, "log_cpue_q", c(0.4, 0.5)))
  grid <- s301_quiet(opal_grid(x, list(a = cfg)))
  fake <- function(obj, ...) x$mcmc$samples[, , names(x$fit$opt$par), drop = FALSE]
  calls <- list(
    opal_build = function() opal_build(x), opal_rtmb = function() opal_rtmb(x),
    opal_update = function() opal_update(x, metadata = list(label = "a")),
    opal_save = function() opal_save(x, file), opal_read = function() opal_read(file),
    opal_clear_cache = function() opal_clear_cache(),
    validate_opal_obj = function() validate_opal_obj(x, results = TRUE),
    opal_fit = function() opal_fit(x),
    opal_attach_fit = function() opal_attach_fit(x, x$fit$opt),
    opal_phases = function() opal_phases(x, log_B0 = 2),
    opal_phase_records = function() opal_phase_records(x), opal_check = function() opal_check(x),
    opal_diagnose = function() opal_diagnose(x), opal_report = function() opal_report(x),
    opal_derived = function() opal_derived(profiled, "profile"),
    get_bounds = function() get_bounds(r, x[["parameters"]]),
    check_estimability = function() { r$fn(x$fit$opt$par); check_estimability(r) },
    opal_estimates = function() opal_estimates(x),
    opal_data_weights = function() opal_data_weights(x),
    opal_compare = function() opal_compare(x, x),
    init_from = function() init_from(cfg, x), opal_profile = function() profiled,
    plot_opal_profile = function() plot_opal_profile(profiled),
    opal_jitter = function() opal_jitter(x, 1L),
    opal_multistart = function() opal_multistart(x, opal_jitter(x, 1L, seed = 1)),
    opal_grid = function() grid,
    opal_mcmc = function() opal_mcmc(x, sampler = fake, check = FALSE),
    opal_attach_mcmc = function() opal_attach_mcmc(x, fake(), check = FALSE),
    opal_grid_mcmc = function() opal_grid_mcmc(grid, sampler = fake, check = FALSE),
    print = function() utils::capture.output(print(x)),
    summary = function() utils::capture.output(print(summary(x))))
  # opal_grid_draws() needs accepted posteriors: it may stop for that, and not at the gate.
  expect_setequal(names(calls), c(setdiff(s301_works, "opal_grid_draws"), "print", "summary"))
  for (fn in names(calls)) expect_no_error(s301_quiet(calls[[fn]]()))
  error <- tryCatch(s301_quiet(opal_grid_draws(grid, 1L)), error = identity)
  expect_false(inherits(error, "opal_engine_unsupported"))
})

test_that("bounds from a runtime are finite and in its order, and none is missing (section 3)", {
  x <- s301_gate_fit()
  r <- opal_rtmb(x, fresh = TRUE)
  b <- get_bounds(r, x[["parameters"]])
  expect_equal(nrow(b), 2L)
  expect_true(all(b$lower <= r$par & r$par <= b$upper))
})

test_that("the gate lets an object of 0.2.0 through (section 3)", {
  old <- s301_quiet(opal_check(s301_fit(s301_object(s301_config(), engine = "0.2.0"))))
  expect_no_error(s301_quiet(opal_catchability(old)))
  expect_no_error(s301_quiet(opal_par_index(old, "log_cpue_q")))
  expect_no_error(s301_quiet(project_selectivity(old)))
  expect_no_error(s301_quiet(plot_catch(old)))
})
