# The review's 16 mistakes, with their text as it is at 917536f1. Rscript mymut4.R <from> <to>
library(testthat); suppressMessages(library(opal)); a <- as.integer(commandArgs(TRUE)); src <- "g917"; t <- "R/tune-sigma-r.R"; b <- "R/bias-adjustment.R"
M <- list(
 step_cut = list(t, "sigma_r * exp(-g / (2 * sum(counted$estimated)))", "sigma_r * exp(max(-g / (2 * sum(counted$estimated)), -log(2)))", "inputs"),
 n_all_counted = list(t, "sigma_r * exp(-g / (2 * sum(counted$estimated)))", "sigma_r * exp(-g / (2 * nrow(counted)))", "main"),
 n_in_se = list(t, "n = sum(counted$estimated),", "n = nrow(counted),", "main"),
 origins_after_return = list(t, '  x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"\n  position <- which(names(x$fit$opt$par) == "log_sigma_r")\n  if (!length(position)) return(x)\n', '  position <- which(names(x$fit$opt$par) == "log_sigma_r")\n  if (!length(position)) return(x)\n  x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"\n', "main"),
 line_zero_settles = list(t, "distance <- path$distance[nrow(path)] <- -fit$change / slope", "distance <- path$distance[nrow(path)] <- probe$distance", "search"),
 held_ignores_change = list(t, "probe$change[1] > max(change, 0) && probe$change[2] < min(change, 0) &&", "probe$change[1] > 0 && probe$change[2] < 0 &&", "search"),
 no_se_limit = list(t, "probe$se <= .opal_sigma_largest_se\n", "TRUE\n", "search"),
 held_dev_kept = list(t, "point$active | (point$held & deviation)", "point$active", "warnings"),
 tolerance_not_passed = list(t, "                               args$check_args$gradient_tolerance)\n  }", "                               1e-3)\n  }", "warnings"),
 weight0_counted = list(t, "lambdas[[block$lambda]] != 0 & !.opal", "TRUE & !.opal", "inputs"),
 fixed_weight_unchecked = list(t, 'if (method == "ss3") .opal_bias_check_formula(fit', 'if (FALSE) .opal_bias_check_formula(fit', "inputs"),
 probe_small_share = list(t, "  share <- 1\n  last_b_change <- NULL", "  share <- 1 / 8\n  last_b_change <- NULL", "search"),
 always_advise_tune = list(t, "if (found$tune) {", "if (TRUE) {", "messages"),
 penalised_weight0 = list(t, "!block$parameter %in% x$random && lambdas[[block$lambda]] > 0", "!block$parameter %in% x$random", "messages"),
 prior_not_said = list(t, "prior = method == \"ss3\" && .opal_sigma_has_prior(x)", "prior = FALSE", "inputs"),
 se_note_lost = list(t, "se_note = .opal_sigma_se_note(held$problem)", "se_note = NA_character_", "warnings"),
 cum_phase_one = list(t, "c(if (others(phases)) 1, unlist", "c(1, unlist", "main"),
 exp_phase_empty = list(t, "phases[frees & !duplicated(phases)]", "phases[!duplicated(phases)]", "main"),
 names_unchecked = list(b, "if (!all(given %in% allowed) || anyDuplicated(given)) {", "if (FALSE) {", "no-estimate"),
 values_unchecked = list(b, 'value("n_passes", 1L)', "1L", "no-estimate"),
 interval = list(t, "number(sigma_r * exp(-1.96 * se))", "number(sigma_r * exp(-1.0 * se))", "warnings"),
 bound_name = list(t, 'sprintf("rdev_y[%d]", moves)', 'sprintf("rdev_y[%d]", moves + 1L)', "no-estimate"),
 was_at_bound = list(t, "was_at_bound = state$mt$at_bound)", "was_at_bound = NULL)", "no-estimate"),
 two_blocks = list(t, "if (is.null(asked[[block$vector]])) next", 'if (block$vector == "init_bias_adj_a") next', "search"))
files <- c(main = "test-tune-sigma-r.R", search = "test-tune-sigma-r-search.R", `no-estimate` = "test-tune-sigma-r-no-estimate.R", messages = "test-tune-sigma-r-messages.R", warnings = "test-tune-sigma-r-warnings.R", inputs = "test-tune-sigma-r-inputs.R", ba = "test-bias-adjustment.R")
ns <- asNamespace("opal"); pk <- as.environment("package:opal"); put <- function(e, n, v) if (exists(n, e, inherits = FALSE)) { if (bindingIsLocked(n, e)) unlockBinding(n, e); assign(n, v, e) }
load_text <- function(text) { e <- new.env(parent = ns); eval(parse(text = text, keep.source = FALSE), e); for (n in ls(e, all.names = TRUE)) { v <- e[[n]]; if (is.function(v)) environment(v) <- ns; put(ns, n, v); put(pk, n, v) } }
source_of <- function(f) paste(readLines(file.path(src, f)), collapse = "\n")
run <- function(f) { x <- as.data.frame(test_file(file.path(src, "tests/testthat", f), package = "opal", load_package = "installed", reporter = "silent", stop_on_failure = FALSE)); bad <- x$failed > 0 | x$error; list(n = sum(bad), first = if (any(bad)) x$test[bad][1] else "", all = sum(x$nb)) }
if (a[1] == 0) { for (f in files) { r <- run(f); cat(f, "expectations", r$all, "failed", r$n, r$first, "\n") }; quit() }
for (i in a[1]:min(a[2], length(M))) { m <- M[[i]]; text <- source_of(m[[1]]); if (length(gregexpr(m[[2]], text, fixed = TRUE)[[1]]) != 1L || !grepl(m[[2]], text, fixed = TRUE)) { cat(names(M)[i], "TEXT NOT UNIQUE\n"); next }
  if (a[1] < 0) next; load_text(sub(m[[2]], m[[3]], text, fixed = TRUE)); hit <- NULL; for (f in files[c(m[[4]], setdiff(names(files), m[[4]]))]) { r <- run(f); if (r$n) { hit <- c(f, r$n, r$first); break } }
  cat(sprintf("%-22s %s\n", names(M)[i], if (is.null(hit)) "NOT NOTICED" else sprintf("noticed: %s, %s, \"%s\"", hit[1], hit[2], hit[3]))); flush(stdout()); load_text(source_of(m[[1]])) }
