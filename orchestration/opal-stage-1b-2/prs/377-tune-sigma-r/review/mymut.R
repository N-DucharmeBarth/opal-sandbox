# Mistakes on purpose for opal_tune_sigma_r() (#377): each must make a test fail.
# Rscript mut.R <from> <to> <worker> <workers>; $OPAL_SRC is the opal checkout, R_LIBS
# holds it installed. The changed source is evaluated into the loaded namespace.
library(testthat); suppressMessages(library(opal)); a <- as.integer(commandArgs(TRUE))
src <- Sys.getenv("OPAL_SRC"); t <- "R/tune-sigma-r.R"; b <- "R/bias-adjustment.R"
M <- list(
 na_se_as_number = list(t, "if (is.null(se)) NA_real_ else se[k]", "if (is.null(se)) 0.1 else se[k]", "main"),
 first_state_b_of_data = list(t, "vectors <- if (is.null(mt)) {", "vectors <- if (TRUE) {", "main"),
 one_deviation_enough = list(t, "if (nrow(counted) < 2L)", "if (nrow(counted) < 1L)", "no-estimate"),
 near_wide = list(t, "near <- max(tolerance, 0.01)", "near <- 0.3", "search"),
 settle_b_two = list(t, "for (k in 1:10) {", "for (k in 1:2) {", "search"),
 start_par_dropped = list(t, "  new$fit$opt$par <- par\n", "", "main"),
 warn_not_once = list(t, "found <- .opal_bias_warn_once(.opal_bias_progress(", "found <- identity(.opal_bias_progress(", "messages"),
 no_final_check = list(t, 'if (check) x <- .opal_run_check(x, "fit", args$check_args)', "", "main"),
 user_tolerance_ignored = list(t, "strict = FALSE,\n                           gradient_tolerance = args$check_args$gradient_tolerance)", "strict = FALSE)", "main"),
 n_ignored_in_se = list(t, "-2 * n * probe$slope", "-2 * 100 * probe$slope", "search"),
 warn_several_dropped = list(t, "several <- .opal_sigma_warn_several(found, fn, method)", "several <- FALSE", "search"),
 probe_refits_uncounted = list(t, "n_refits = nrow(path) + probe_refits)", "n_refits = nrow(path))", "search"),
 origins_kept = list(t, '  x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"\n', "", "main"),
 ss3_floor = list(t, "sqrt(max(1 - g / nrow(counted), 0.25))", "sqrt(max(1 - g / nrow(counted), 0.95))", "main"),
 probe_failure_ignored = list(t, 'if (!is.null(probe$failed)) return(end("failed", probe$failed))', "", "search"),
 no_hessian_text = list(t, 'number <- function(x) format(signif(x, 3))\n  text', 'number <- function(x) "x"\n  text', "no-estimate"))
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
