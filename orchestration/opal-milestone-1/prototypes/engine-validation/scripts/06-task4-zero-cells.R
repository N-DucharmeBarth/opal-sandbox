# Task 4: zero-cell composition likelihood (Dirichlet-multinomial and multinomial). Needs the patched opal (OPAL_LIB=/home/user/work/lib2;
# option opal.skip_zero_cells switches the shortcut on). Identity of objective and gradient, tape size and gradient time before/after.
Sys.setenv(OPAL_LIB = "/home/user/work/lib2")
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
stopifnot(is.function(opal:::.opal_skip_zero_cells))
nops <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
med <- function(f, n) median(replicate(n, system.time(f())[[3]]))
cases <- list()
add <- function(label, data, parameters, map) cases[[label]] <<- list(data = data, parameters = parameters, map = map)
for (nm in c("io-yft", "epo-bet", "npo-swo", "wcpo-bet", "opaka")) { m <- model_inputs(nm); add(paste0(nm, " (", c("io-yft"="DM","epo-bet"="mult","npo-swo"="mult","wcpo-bet"="mult","opaka"="none")[[nm]], ")"), m$data, m$parameters, m$map) }
# bundled io_yft_data (C2, multinomial) and the same with the Dirichlet-multinomial switch
add("io_yft_data bundled (mult)", io_yft_data, io_yft_parameters, io_yft_map)
dd <- io_yft_data; dd$lf_switch <- 3L; add("io_yft_data bundled (DM, switched)", dd, io_yft_parameters, io_yft_map)
# bundled opal_baseline switched to DM where integer counts exist
db <- opal_baseline_data; if (!is.null(db$lf_obs_ints)) { db$lf_switch <- 3L; add("opal_baseline lf (DM, switched)", db, opal_baseline_parameters, opal_baseline_map) }
cat("bundled lists without compositions: opaka_data (no lf), wcpo_bet_data (no lf/wf in the list)\n")
res <- list()
for (lab in names(cases)) { cs <- cases[[lab]]; cat("==", lab, "\n"); flush.console()
  mk <- function(skip) { options(opal.skip_zero_cells = skip); tb <- system.time(o <- tryCatch(RTMB::MakeADFun(func = cmb(opal_model, cs$data), parameters = cs$parameters, map = cs$map, silent = TRUE), error = function(e) { cat("  BUILD ERROR:", conditionMessage(e), "\n"); NULL }))[[3]]; if (!is.null(o)) attr(o, "build") <- tb; o }
  a <- mk(FALSE); b <- mk(TRUE); if (is.null(a) || is.null(b)) { res[[lab]] <- list(error = TRUE); next }
  p <- a$par; set.seed(2); q <- p + rnorm(length(p), 0, 0.02)
  fa <- a$fn(p); fb <- b$fn(p); fa2 <- a$fn(q); fb2 <- b$fn(q); ga <- a$gr(q); gb <- b$gr(q); ga0 <- a$gr(p); gb0 <- b$gr(p)
  r <- list(npar = length(p), ops_before = nops(a), ops_after = nops(b), build_before = attr(a, "build"), build_after = attr(b, "build"),
    fn_rel_p = abs(fa - fb) / abs(fa), fn_rel_q = abs(fa2 - fb2) / abs(fa2), gr_rel_q = max(abs(ga - gb)) / max(abs(ga)), gr_rel_p = max(abs(ga0 - gb0)) / max(abs(ga0)), gr_abs_p = max(abs(ga0 - gb0)), gr_max_p = max(abs(ga0)), gr_max_q = max(abs(ga)), fn_p = fa)
  nrep <- 25; tg <- sapply(1:nrep, function(i) { z <- p + rnorm(length(p), 0, 1e-6); c(system.time(a$gr(z))[[3]], system.time(b$gr(z))[[3]]) })
  r$gr_ms_before <- 1000 * median(tg[1, ]); r$gr_ms_after <- 1000 * median(tg[2, ]); r$load <- load1()
  cat(sprintf("  ops %d -> %d (%.1f%%); gr ms %.1f -> %.1f; fn rel %.2e / %.2e; gr rel %.2e / %.2e; load %.1f\n", r$ops_before, r$ops_after, 100 * (r$ops_after / r$ops_before - 1), r$gr_ms_before, r$gr_ms_after, r$fn_rel_p, r$fn_rel_q, r$gr_rel_p, r$gr_rel_q, r$load)); flush.console()
  res[[lab]] <- r; rm(a, b); gc(FALSE) }
saveRDS(res, file.path(OUT, "t4-zero-cells.rds")); print(do.call(rbind, lapply(res, function(r) if (isTRUE(r$error)) NULL else as.data.frame(r[c("npar","ops_before","ops_after","gr_ms_before","gr_ms_after","fn_rel_p","fn_rel_q","gr_rel_q","gr_abs_p","gr_max_p")]))))
