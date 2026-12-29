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
 count_all_devs = list(t, "count <- !is.na(se)", "se[is.na(se)] <- 0; count <- rep(TRUE, length(se))", "main"),
 recruitment_only = list(t, "count <- !is.na(se)", "count <- !is.na(se) & seq_along(se) <= length(mt$se_y)", "main"),
 opal_weight = list(t, ".opal_sigma_penalty_slope(counted$dev, sum(counted$b), sigma_r)", ".opal_sigma_penalty_slope(counted$dev, nrow(counted), sigma_r)", "main"),
 penalty_half = list(t, "w - sum(dev^2) / sigma_r^2", "w - sum(dev^2) / (2 * sigma_r^2)", "main"),
 fixed_devs_in_ss3 = list(t, ".opal_sigma_penalty_slope(dev, length(dev), sigma_r)", ".opal_sigma_penalty_slope(dev, sum(.opal_bias_estimated(x, block$parameter)), sigma_r)", "main"),
 lambda_ignored = list(t, "own <- own + lambdas[[block$lambda]] * .opal", "own <- own + .opal", "main"),
 slope_sign = list(t, "sqrt(max(1 - g / nrow(counted), 0.25))", "sqrt(max(1 + g / nrow(counted), 0.25))", "main"),
 se_wrong_hessian = list(t, "hessian[k, k] <- hessian[k, k] + 2 *", "hessian[k, k] <- hessian[k, k] + 4 *", "main"),
 se_ignores_bounds = list(t, "active <- append(.opal_bias_point(x)$active, FALSE, after = k - 1L)", "active <- rep(FALSE, length(free$par))", "main"),
 settle_on_change = list(t, "if (b_settled && abs(distance) <= tolerance)", "if (abs(fit$change) <= tolerance && fit$b_change <= tolerance)", "search"),
 b_not_settled = list(t, "if (b_settled && abs(distance) <= tolerance)", "if (tested && abs(distance) <= tolerance)", "search"),
 maximum_accepted = list(t, "towards <- !is.na(slope) && slope < 0", "towards <- !is.na(slope)", "search"),
 informed_always = list(t, 'if (probe$held) "settled" else "uninformed"', '"settled"', "search"),
 probe_lower_only = list(t, "change[1] > 0 && change[2] < 0 &&", "change[1] > 0 &&", "search"),
 probe_upper_only = list(t, "change[1] > 0 && change[2] < 0 &&", "change[2] < 0 &&", "search"),
 away_reversed = list(t, "side * change > 0]", "side * change < 0]", "search"),
 last_fit_unmarked = list(t, "outcome = found$outcome, sigma_r = NA_real_,", "outcome = found$outcome, sigma_r = exp(found$value),", "no-estimate"),
 collapse_at_once = list(t, "if (beyond == 2L)", "if (beyond == 1L)", "search"),
 never_collapses = list(t, "if (beyond == 2L)", "if (beyond == 1e9)", "search"),
 last_as_answer = list(t, 'return(end("not_settled"))', 'return(end("settled"))', "search"),
 collapse_returned = list(t, 'if (found$outcome != "settled") {', 'if (!found$outcome %in% c("settled", "collapsed")) {', "no-estimate"),
 no_step_limit = list(t, "step <- min(max(step, -largest_step), largest_step)", "step <- step", "search"),
 probe_b_lags = list(t, "if (!is.null(fit$failed) || fit$b_change <= max(tolerance, abs(fit$change))) break", "break", "search"),
 loose_when_flat = list(t, "fit$b_change <= tolerance * min(1, -slope)", "fit$b_change <= tolerance", "search"),
 no_waiting_for_b = list(t, "if (stay && !b_settled) step <- 0", "", "search"),
 creeping = list(t, "if (!towards && abs(step) < shortest_step)", "if (is.null(last) && abs(step) < shortest_step)", "search"),
 close_refits = list(t, "closest <- max(tolerance, 1e-3)", "closest <- 0", "search"),
 start_not_shifted = list(t, "shifted <- par[position] + shift[free]", "shifted <- par[position]", "main"),
 start_half_shift = list(t, ".opal_bias_values(x, block) * old_sigma_r^2) / 2", ".opal_bias_values(x, block) * old_sigma_r^2)", "main"),
 start_over_bound = list(t, "shifted <- pmin(shifted, x$bounds$upper[position])", "shifted <- shifted", "main"),
 sigma_left_free = list(t, "x$map$log_sigma_r <- factor(NA)", "x$map$log_sigma_r <- factor(1)", "main"),
 start_is_estimate = list(t, "if (estimated) 0.6 else", "if (FALSE) 0.6 else", "main"),
 record_input_b = list(t, "bias_adj_y = x$data[[\"bias_adj_y\"]], init", "bias_adj_y = fit$data[[\"bias_adj_y\"]], init", "main"),
 message_random = list(t, "!block$parameter %in% x$random && any", "any", "messages"),
 no_message = list(b, "  .opal_inform_sigma_r_estimated(x)\n", "", "messages"),
 message_repeated = list(b, "opal_fit_sigma_r_estimated = function(m) {\n      if (repeated(m)) invokeRestart(\"muffleMessage\")", "opal_fit_sigma_r_estimated = function(m) {\n      if (FALSE) invokeRestart(\"muffleMessage\")", "messages"),
 prior_silent = list(t, 'if (method == "update") .opal_inform_sigma_r_prior(fit, fn)', "", "messages"))
files <- c(main = "test-tune-sigma-r.R", search = "test-tune-sigma-r-search.R", `no-estimate` = "test-tune-sigma-r-no-estimate.R", messages = "test-tune-sigma-r-messages.R")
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
