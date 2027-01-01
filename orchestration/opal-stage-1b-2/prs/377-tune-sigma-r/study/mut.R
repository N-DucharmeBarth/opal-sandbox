# Mistakes on purpose for opal_tune_sigma_r() (#377): each must make a test fail.
# Rscript mut.R <from> <to> <worker> <workers>; $OPAL_SRC is the opal checkout, R_LIBS
# holds it installed. The changed source is evaluated into the loaded namespace.
library(testthat); suppressMessages(library(opal)); a <- as.integer(commandArgs(TRUE))
src <- Sys.getenv("OPAL_SRC"); t <- "R/tune-sigma-r.R"; b <- "R/bias-adjustment.R"
M <- list( # name, file, right, wrong, test files that should notice
 none = list(t, "largest_step <- log(2)", "largest_step <- log(2)", "all"),
 variance_only = list(t, "sqrt(stats::var(counted$dev) + mean(counted$se^2))", "sqrt(stats::var(counted$dev))", "main"),
 mean_of_se = list(t, "mean(counted$se^2)", "mean(counted$se)^2", "main"),
 second_moment = list(t, "stats::var(counted$dev) +", "mean(counted$dev^2) +", "main"),
 count_all_devs = list(t, "estimated <- !is.na(se)", "se[is.na(se)] <- 0; estimated <- rep(TRUE, length(se))", "main"),
 recruitment_only = list(t, "estimated <- !is.na(se)", "estimated <- !is.na(se) & seq_along(se) <= length(mt$se_y)", "main"),
 opal_weight = list(t, ".opal_sigma_penalty_slope(counted$dev, sum(counted$b), sigma_r)", ".opal_sigma_penalty_slope(counted$dev, nrow(counted), sigma_r)", "main"),
 penalty_half = list(t, "w - sum(dev^2) / sigma_r^2", "w - sum(dev^2) / (2 * sigma_r^2)", "main"),
 fixed_devs_in_ss3 = list(t, ".opal_sigma_penalty_slope(dev, length(dev), sigma_r)", ".opal_sigma_penalty_slope(dev, sum(.opal_bias_estimated(x, block$parameter)), sigma_r)", "main"),
 lambda_ignored = list(t, "own <- own + lambdas[[block$lambda]] * .opal", "own <- own + .opal", "main"),
 slope_sign = list(t, "  -.opal_sigma_ss3_slope(x, counted, sigma_r) /", "  .opal_sigma_ss3_slope(x, counted, sigma_r) /", "main"),
 se_wrong_hessian = list(t, "hessian[k, k] <- hessian[k, k] + 2 *", "hessian[k, k] <- hessian[k, k] + 4 *", "main"),
 se_ignores_bounds = list(t, "active <- append(point$active | (point$held & deviation), FALSE, after = k - 1L)", "active <- rep(FALSE, length(free$par))", "main"),
 settle_on_change = list(t, "if (b_settled && abs(distance) <= tolerance)", "if (abs(fit$change) <= tolerance && fit$b_change <= tolerance)", "search"),
 b_not_settled = list(t, "if (b_settled && abs(distance) <= tolerance)", "if (tested && abs(distance) <= tolerance)", "search"),
 maximum_accepted = list(t, "towards <- !is.na(slope) && slope < 0", "towards <- !is.na(slope)", "search"),
 informed_always = list(t, 'if (.opal_sigma_held(probe, fit$change)) "settled" else "uninformed"', '"settled"', "search"),
 probe_lower_only = list(t, "probe$change[1] > max(change, 0) && probe$change[2] < min(change, 0) &&", "probe$change[1] > max(change, 0) &&", "search"),
 probe_upper_only = list(t, "probe$change[1] > max(change, 0) && probe$change[2] < min(change, 0) &&", "probe$change[2] < min(change, 0) &&", "search"),
 away_reversed = list(t, "side * change > 0]", "side * change < 0]", "search"),
 last_fit_unmarked = list(t, "outcome = found$outcome, sigma_r = NA_real_,", "outcome = found$outcome, sigma_r = exp(found$value),", "no-estimate"),
 collapse_at_once = list(t, "if (beyond == 2L)", "if (beyond == 1L)", "search"),
 never_collapses = list(t, "if (beyond == 2L)", "if (beyond == 1e9)", "search"),
 last_as_answer = list(t, 'return(end("not_settled"))', 'return(end("settled"))', "search"),
 collapse_returned = list(t, 'if (found$outcome != "settled") {', 'if (!found$outcome %in% c("settled", "collapsed")) {', "no-estimate"),
 no_step_limit = list(t, "step <- min(max(step, -largest_step), largest_step)", "step <- step", "search"),
 probe_b_lags = list(t, "if (fit$b_change <= enough) break", "break", "search"),
 loose_when_flat = list(t, "if (tested) tolerance * min(1, -slope) else tolerance", "tolerance", "search"),
 no_waiting_for_b = list(t, "if (stay && !b_settled) step <- 0", "", "search"),
 creeping = list(t, "if (!towards && abs(step) < shortest_step)", "if (is.null(last) && abs(step) < shortest_step)", "search"),
 close_refits = list(t, "closest <- max(tolerance, 1e-3)", "closest <- 0", "search"),
 start_not_shifted = list(t, "shifted <- par[position] + shift[free]", "shifted <- par[position]", "main"),
 start_half_shift = list(t, ".opal_bias_values(x, block) * old_sigma_r^2) / 2", ".opal_bias_values(x, block) * old_sigma_r^2)", "main"),
 start_over_bound = list(t, "shifted <- pmin(shifted, x$bounds$upper[position])", "shifted <- shifted", "main"),
 sigma_left_free = list(t, "x$map$log_sigma_r <- factor(NA)", "x$map$log_sigma_r <- factor(1)", "main"),
 start_is_estimate = list(t, "if (estimated) 0.6 else", "if (FALSE) 0.6 else", "main"),
 record_input_b = list(t, "bias_adj_y = bias$bias_adj_y, init", "bias_adj_y = fit$data[[\"bias_adj_y\"]], init", "main"),
 message_random = list(t, "!block$parameter %in% x$random && lambdas", "lambdas", "messages"),
 no_message = list(b, "  .opal_inform_sigma_r_estimated(x)\n", "", "messages"),
 message_repeated = list(b, "opal_fit_sigma_r_estimated = function(m) {\n      if (repeated(m)) invokeRestart(\"muffleMessage\")", "opal_fit_sigma_r_estimated = function(m) {\n      if (FALSE) invokeRestart(\"muffleMessage\")", "messages"),
 # The reviewer's, for the code as it is now.
 na_se_as_number = list(t, 'list(se = NA_real_, problem = "no_minimum")', 'list(se = 0.1)', "warnings"),
 first_state_b_of_data = list(t, "vectors <- if (is.null(mt)) {", "vectors <- if (TRUE) {", "main"),
 one_deviation_enough = list(t, "if (sum(counted$estimated) < 2L)", "if (sum(counted$estimated) < 1L)", "no-estimate"),
 near_wide = list(t, "near <- max(tolerance, 0.01)", "near <- 0.3", "search"),
 settle_b_two = list(t, "for (k in 1:10) {", "for (k in 1:2) {", "search"),
 start_par_dropped = list(t, "  new$fit$opt$par <- par\n", "", "main"),
 warn_not_once = list(t, "found <- .opal_bias_warn_once(.opal_bias_progress(", "found <- identity(.opal_bias_progress(", "warnings"),
 no_final_check = list(t, 'if (check) x <- .opal_run_check(x, "fit", args$check_args)', "", "main"),
 user_tolerance_ignored = list(t, "strict = FALSE,\n                           gradient_tolerance = args$check_args$gradient_tolerance)", "strict = FALSE)", "no-estimate"),
 n_ignored_in_se = list(t, "1 / sqrt(-2 * n * probe$slope)", "1 / sqrt(-2 * 100 * probe$slope)", "main"),
 warn_several_dropped = list(t, "several <- .opal_sigma_warn_several(found, fn, method)", "several <- FALSE", "warnings"),
 probe_refits_uncounted = list(t, "n_refits = NROW(path) + probe_refits)", "n_refits = NROW(path))", "search"),
 origins_kept = list(t, '  x$configuration$origins[c("parameters", "map")] <- "supplied"\n', "", "main"),
 ss3_floor = list(t, "-.opal_sigma_ss3_slope(x, counted, sigma_r) / (2 * sum(counted$estimated))", "log(max(1 - .opal_sigma_ss3_slope(x, counted, sigma_r) / sum(counted$estimated), 0.25)) / 2", "inputs"),
 probe_failure_ignored = list(t, 'if (!is.null(probe$failed)) return(end("failed", probe))', "", "search"),
 text_without_numbers = list(t, 'number <- function(x) format(signif(x, 3))\n  text', 'number <- function(x) "x"\n  text', "no-estimate"),
 # For the fixes of the review.
 never_averaged = list(t, "max(share / 2, 1 / 8) else share", "share else share", "search"),
 always_averaged = list(t, "b_change > 0.9 * last_b_change", "TRUE", "search"),
 averaged_after_moves = list(t, "same_place && b_change", "b_change", "search"),
 share_not_in_probe = list(t, "share <- .opal_sigma_share(share, fit$b_change, last_b_change, 0, enough)", "", "search"),
 share_ignored = list(t, "if (share == 1) return(asked)", "return(asked)", "search"),
 share_reversed = list(t, "used + share * (asked[[block$vector]] - used)", "asked[[block$vector]] + share * (used - asked[[block$vector]])", "search"),
 settled_on_asked = list(t, "b_change = max(abs(.opal_sigma_b_change(x, vectors))),", "b_change = share * max(abs(.opal_sigma_b_change(x, vectors))),", "search"),
 b_change_zero = list(t, "b_change = max(abs(.opal_sigma_b_change(x, vectors))),", "b_change = 0,", "main"),
 limit_of_1 = list(t, ".opal_sigma_largest_se <- 0.5", ".opal_sigma_largest_se <- 1", "search"),
 no_se_note = list(t, "se_note = .opal_sigma_se_note(held$problem),", "se_note = NA_character_,", "warnings"),
 fixed_values_out = list(t, 'if (method == "ss3") estimated | unlist(.opal_sigma_fixed(x)) else estimated', "estimated", "main"),
 fixed_values_in_update = list(t, 'if (method == "ss3") estimated |', "if (TRUE) estimated |", "main"),
 fixed_zeros_in = list(t, " &\n      as.numeric(parameters[[block$parameter]]) != 0", "", "main"),
 bounds_in_ss3 = list(t, "!.opal_bias_estimated(x, block$parameter) &", "", "main"),
 number_not_checked = list(t, "  .opal_sigma_check_number(estimated, fn)\n", "", "no-estimate"),
 bound_not_named = list(t, "moves <- moves[moves %in% bound]", "moves <- integer()", "no-estimate"),
 collapse_never_up = list(t, "if (!length(up)) {", "if (TRUE) {", "no-estimate"),
 adjust_repeats = list(b, "if (informed) invokeRestart(\"muffleMessage\")", "", "warnings"),
 not_found_said = list(t, "  .opal_inform_sigma_r_found(.opal_sigma_value(x), found$probe_se, fn, method,", "  list(.opal_sigma_value(x), found$probe_se, fn, method,", "warnings"),
 prior_silent = list(t, 'if (method == "update") .opal_inform_sigma_r_prior(fit, fn)', "", "inputs"),
 # The five of the second look at the fixes.
 share_of_two_blocks = list(t, "if (is.null(asked[[block$vector]])) next", 'if (block$vector == "init_bias_adj_a") next', "search"),
 fixed_counted_in_n = list(t, "n = sum(counted$estimated),", "n = nrow(counted),", "main"),
 bound_names_wrong = list(t, 'sprintf("rdev_y[%d]", moves)', 'sprintf("rdev_y[%d]", moves + 1L)', "no-estimate"),
 was_at_bound_lost = list(t, "was_at_bound = state$mt$at_bound)", "was_at_bound = NULL)", "search"),
 interval_one_sided = list(t, "number(sigma_r * exp(-1.96 * se))", "number(sigma_r * exp(-1.0 * se))", "warnings"),
 # For the fixes of the independent review.
 line_zero_settles = list(t, "distance <- path$distance[nrow(path)] <- -fit$change / slope", "distance <- path$distance[nrow(path)] <- probe$distance", "search"),
 change_not_between = list(t, "probe$change[1] > max(change, 0) && probe$change[2] < min(change, 0)", "probe$change[1] > 0 && probe$change[2] < 0", "search"),
 share_kept_in_probe = list(t, "  share <- 1\n  last_b_change <- NULL\n  for", "  share <- 1 / 8\n  last_b_change <- NULL\n  for", "search"),
 origins_late = list(t, "  x$configuration$origins[c(\"parameters\", \"map\")] <- \"supplied\"\n  position <- which(names(x$fit$opt$par) == \"log_sigma_r\")\n  if (!length(position)) return(x)\n", "  position <- which(names(x$fit$opt$par) == \"log_sigma_r\")\n  if (!length(position)) return(x)\n", "main"),
 held_stays_in = list(t, "point$active | (point$held & deviation)", "point$active", "main"),
 tolerance_not_for_se = list(t, "    held <- .opal_sigma_ss3_se(x, found$state$counted, .opal_sigma_value(x),\n                               args$check_args$gradient_tolerance)", "    held <- .opal_sigma_ss3_se(x, found$state$counted, .opal_sigma_value(x), 1e-3)", "no-estimate"),
 tolerance_not_first = list(t, "fn, estimated, args$check_args$gradient_tolerance)", "fn, estimated, 1e-3)", "no-estimate"),
 weight_0_counts = list(t, "lambdas[[block$lambda]] != 0 & !", "!", "inputs"),
 weight_2_accepted = list(t, "  if (method == \"ss3\") .opal_bias_check_formula(fit, fn, Map(`|`, estimated, .opal_sigma_fixed(fit)))\n", "", "inputs"),
 advice_always = list(t, "    if (found$tune) {", "    if (TRUE) {", "messages"),
 weight_0_penalised = list(t, "!block$parameter %in% x$random && lambdas[[block$lambda]] > 0", "!block$parameter %in% x$random", "messages"),
 names_not_checked = list(b, "if (!all(given %in% allowed) || anyDuplicated(given)) {", "if (FALSE) {", "search"),
 values_not_checked = list(b, "value(\"n_passes\", 1L), TRUE, value(\"newton_steps\", 0L)", "2L, TRUE, 5L", "search"),
 control_not_checked = list(b, "if (!is.null(args[[\"control\"]])) .opal_validate_named_list(args[[\"control\"]], \"control\")", "", "search"),
 phase_1_kept = list(t, "used <- sort(unique(c(if (others(phases)) 1,", "used <- sort(unique(c(1,", "search"),
 empty_phase_kept = list(t, "return(phases[frees & !duplicated(phases)])", "return(phases[!duplicated(phases)])", "search"),
 doubles_named = list(t, "away <- unique(vapply(signif(away, 3), format, \"\"))", "away <- vapply(signif(away, 3), format, \"\")", "search"),
 prior_unsaid = list(t, "prior = method == \"ss3\" && .opal_sigma_has_prior(x))", "prior = FALSE)", "inputs"),
 # For the check after it.
 jump_measured = list(t, "min(abs(fit$change), .opal_sigma_b_loose)", "abs(fit$change)", "search"),
 jump_no_failure = list(t, "if (is.null(fit$failed) && fit$b_change > max(tolerance, .opal_sigma_b_loose)) {", "if (FALSE) {", "search"),
 jump_no_advice = list(t, "if (length(.opal_sigma_at_bound_moves(fit$state, tolerance))) {", "if (FALSE) {", "search"),
 bounds_supplied = list(t, "origins[c(\"parameters\", \"map\")] <-", "origins[c(\"parameters\", \"map\", \"bounds\")] <-", "main"),
 change_from_value = list(t, "change <- probe$change\n", "change <- probe$change <- log(probe$path$implied / probe$path$sigma_r)\n", "inputs"),
 step_all_rows = list(t, "/ (2 * sum(counted$estimated))", "/ (2 * nrow(counted))", "main"),
 half_step_floor = list(t, "-.opal_sigma_ss3_slope(x, counted, sigma_r) / (2 * sum(counted$estimated))", "max(-.opal_sigma_ss3_slope(x, counted, sigma_r) / (2 * sum(counted$estimated)), -0.5)", "inputs"),
 bounds_forgotten = list(t, "was_at_bound = .opal_sigma_bounds_met(state)))", "was_at_bound = state$mt$at_bound))", "search"),
 bounds_last_only = list(t, "list(rdev_y = union(before$rdev_y, now$rdev_y),", "list(rdev_y = now$rdev_y,", "search"),
 bounds_test_lost = list(t, "probe$met <- state$was_at_bound <- .opal_sigma_bounds_met(fit$state)", "probe$met <- NULL", "search"))
files <- c(main = "test-tune-sigma-r.R", search = "test-tune-sigma-r-search.R", `no-estimate` = "test-tune-sigma-r-no-estimate.R", messages = "test-tune-sigma-r-messages.R", warnings = "test-tune-sigma-r-warnings.R", inputs = "test-tune-sigma-r-inputs.R")
ns <- asNamespace("opal"); pk <- as.environment("package:opal")
put <- function(e, n, v) { if (exists(n, e, inherits = FALSE)) { if (bindingIsLocked(n, e)) unlockBinding(n, e); assign(n, v, e) } }
load_text <- function(text) { e <- new.env(parent = ns); eval(parse(text = text, keep.source = FALSE), e)
  for (n in ls(e, all.names = TRUE)) { v <- e[[n]]; if (is.function(v)) environment(v) <- ns; put(ns, n, v); put(pk, n, v) } }
source_of <- function(f) paste(readLines(file.path(src, f)), collapse = "\n")
run <- function(f) { x <- as.data.frame(test_file(file.path(src, "tests/testthat", f), package = "opal", load_package = "installed", reporter = "silent", stop_on_failure = FALSE))
  bad <- x$failed > 0 | x$error; list(n = sum(bad), first = if (any(bad)) x$test[bad][1] else "") }
k <- a[1]:min(a[2], length(M)); for (i in k[k %% a[4] == a[3] %% a[4]]) { m <- M[[i]]; text <- source_of(m[[1]])
  if (length(gregexpr(m[[2]], text, fixed = TRUE)[[1]]) != 1L || !grepl(m[[2]], text, fixed = TRUE)) { cat(names(M)[i], "TEXT NOT UNIQUE\n"); next }
  load_text(sub(m[[2]], m[[3]], text, fixed = TRUE)); todo <- if (m[[4]] == "all") files else files[c(m[[4]], setdiff(names(files), m[[4]]))]
  hit <- NULL; for (f in todo) { r <- run(f); if (r$n) { hit <- c(f, r$n, r$first); break } }
  cat(sprintf("%-18s %s\n", names(M)[i], if (is.null(hit)) "NOT NOTICED" else sprintf("noticed: %s, %s tests, first \"%s\"", hit[1], hit[2], hit[3]))); flush(stdout())
  load_text(source_of(m[[1]])) }
