# The review's 16 mistakes, with their text as it is at 5009f5d4, and 16 new ones in the changed code. Rscript mymut3.R <from> <to>
library(testthat); suppressMessages(library(opal)); a <- as.integer(commandArgs(TRUE)); src <- "fix"; t <- "R/tune-sigma-r.R"; b <- "R/bias-adjustment.R"
M <- list(
 na_se_as_number = list(t, 'if (is.null(se)) list(se = NA_real_, problem = "no_minimum") else', 'if (is.null(se)) list(se = 0.1) else', "warnings"),
 first_state_b_of_data = list(t, "vectors <- if (is.null(mt)) {", "vectors <- if (TRUE) {", "main"),
 one_deviation_enough = list(t, "if (sum(counted$estimated) < 2L)", "if (sum(counted$estimated) < 1L)", "no-estimate"),
 near_wide = list(t, "near <- max(tolerance, 0.01)", "near <- 0.3", "search"),
 settle_b_two = list(t, "for (k in 1:10) {", "for (k in 1:2) {", "search"),
 start_par_dropped = list(t, "  new$fit$opt$par <- par\n", "", "main"),
 warn_not_once = list(t, "found <- .opal_bias_warn_once(.opal_bias_progress(", "found <- identity(.opal_bias_progress(", "warnings"),
 no_final_check = list(t, 'if (check) x <- .opal_run_check(x, "fit", args$check_args)', "", "main"),
 user_tolerance_ignored = list(t, "strict = FALSE,\n                           gradient_tolerance = args$check_args$gradient_tolerance)", "strict = FALSE)", "warnings"),
 n_ignored_in_se = list(t, "1 / sqrt(-2 * n * probe$slope)", "1 / sqrt(-2 * 100 * probe$slope)", "search"),
 warn_several_dropped = list(t, "several <- .opal_sigma_warn_several(found, fn, method)", "several <- FALSE", "warnings"),
 probe_refits_uncounted = list(t, "n_refits = NROW(path) + probe_refits)", "n_refits = NROW(path))", "search"),
 origins_kept = list(t, '  x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"\n', "", "warnings"),
 ss3_floor = list(t, "sqrt(max(1 - g / sum(counted$estimated), 0.25))", "sqrt(max(1 - g / sum(counted$estimated), 0.95))", "main"),
 probe_failure_ignored = list(t, 'if (!is.null(probe$failed)) return(end("failed", probe))', "", "search"),
 no_hessian_text = list(t, 'number <- function(x) format(signif(x, 3))\n  text', 'number <- function(x) "x"\n  text', "no-estimate"),
 share_not_applied = list(t, "used + share * (asked[[block$vector]] - used)", "used + (asked[[block$vector]] - used)", "search"),
 share_of_two_blocks = list(t, "if (is.null(asked[[block$vector]])) next", 'if (block$vector == "init_bias_adj_a") next', "search"),
 share_always_halved = list(t, "same_place && b_change > 0.9 * last_b_change", "b_change > 0", "search"),
 share_anywhere = list(t, "same_place <- abs(move) <= b_change / 10", "same_place <- TRUE", "search"),
 share_no_floor = list(t, "max(share / 2, 1 / 8)", "share / 2", "search"),
 share_only_half = list(t, "max(share / 2, 1 / 8)", "1 / 2", "search"),
 b_change_after_share = list(t, "b_change = max(abs(.opal_sigma_b_change(x, vectors)))", "b_change = share * max(abs(.opal_sigma_b_change(x, vectors)))", "search"),
 settle_b_no_share = list(t, "    share <- .opal_sigma_share(share, fit$b_change, last_b_change, 0, enough)\n", "", "search"),
 fixed_not_counted = list(t, "estimated | (!free & dev != 0)", "estimated", "main"),
 fixed_counted_in_n = list(t, "n = sum(counted$estimated),", "n = nrow(counted),", "main"),
 fixed_counted_in_step = list(t, "1 - g / sum(counted$estimated)", "1 - g / nrow(counted)", "main"),
 zero_counted = list(t, "(!free & dev != 0)", "(!free)", "main"),
 bound_names_wrong = list(t, 'sprintf("rdev_y[%d]", moves)', 'sprintf("rdev_y[%d]", moves + 1L)', "no-estimate"),
 was_at_bound_lost = list(t, "was_at_bound = state$mt$at_bound)", "was_at_bound = NULL)", "no-estimate"),
 interval_one_sided = list(t, "number(sigma_r * exp(-1.96 * se))", "number(sigma_r * exp(-1.0 * se))", "warnings"),
 message_every_refit = list(b, "      if (informed) invokeRestart(\"muffleMessage\")\n", "", "warnings"))
files <- c(main = "test-tune-sigma-r.R", search = "test-tune-sigma-r-search.R", `no-estimate` = "test-tune-sigma-r-no-estimate.R", messages = "test-tune-sigma-r-messages.R", warnings = "test-tune-sigma-r-warnings.R", inputs = "test-tune-sigma-r-inputs.R")
ns <- asNamespace("opal"); pk <- as.environment("package:opal"); put <- function(e, n, v) if (exists(n, e, inherits = FALSE)) { if (bindingIsLocked(n, e)) unlockBinding(n, e); assign(n, v, e) }
load_text <- function(text) { e <- new.env(parent = ns); eval(parse(text = text, keep.source = FALSE), e); for (n in ls(e, all.names = TRUE)) { v <- e[[n]]; if (is.function(v)) environment(v) <- ns; put(ns, n, v); put(pk, n, v) } }
source_of <- function(f) paste(readLines(file.path(src, f)), collapse = "\n")
run <- function(f) { x <- as.data.frame(test_file(file.path(src, "tests/testthat", f), package = "opal", load_package = "installed", reporter = "silent", stop_on_failure = FALSE)); bad <- x$failed > 0 | x$error; list(n = sum(bad), first = if (any(bad)) x$test[bad][1] else "", all = sum(x$nb)) }
if (a[1] == 0) { for (f in files) { r <- run(f); cat(f, "expectations", r$all, "failed", r$n, r$first, "\n") }; quit() }
for (i in a[1]:min(a[2], length(M))) { m <- M[[i]]; text <- source_of(m[[1]]); if (length(gregexpr(m[[2]], text, fixed = TRUE)[[1]]) != 1L || !grepl(m[[2]], text, fixed = TRUE)) { cat(names(M)[i], "TEXT NOT UNIQUE\n"); next }
  if (a[1] < 0) next; load_text(sub(m[[2]], m[[3]], text, fixed = TRUE)); hit <- NULL; for (f in files[c(m[[4]], setdiff(names(files), m[[4]]))]) { r <- run(f); if (r$n) { hit <- c(f, r$n, r$first); break } }
  cat(sprintf("%-22s %s\n", names(M)[i], if (is.null(hit)) "NOT NOTICED" else sprintf("noticed: %s, %s, \"%s\"", hit[1], hit[2], hit[3]))); flush(stdout()); load_text(source_of(m[[1]])) }
