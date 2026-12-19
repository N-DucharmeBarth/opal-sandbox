# Usage: Rscript --no-init-file 01-measure.R <ss|cur> <T> [Frand=1] [compress=1] [reps=3]
a <- commandArgs(TRUE); form <- a[1]; T <- as.integer(a[2]); Frand <- if (length(a) >= 3) a[3] == "1" else TRUE
comp <- if (length(a) >= 4) as.integer(a[4]) else 1L; nreps <- if (length(a) >= 5) as.integer(a[5]) else 3L
here <- Sys.getenv("P2_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space")
source(file.path(here, "scripts/model.R")); invisible(TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB"))
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024 / 1024
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1]); tm <- function(e) system.time(e)[[3]]
lab <- sprintf("%s-T%04d-F%d-c%d", form, T, Frand, comp); R <- list(label = lab, form = form, T = T, Frand = Frand, compress = comp, load_start = load1())
sv <- function() saveRDS(R, file.path(here, "output", paste0("res-", lab, ".rds")))
logm <- function(...) { cat(sprintf("[%s %.0fs hwm %.2fGB load %.1f] ", lab, proc.time()[[3]], hwm(), load1()), sprintf(...), "\n", sep = ""); flush.console() }
Dall <- readRDS(file.path(here, "output/simdata.rds")); dat <- subset_data(Dall, T)
Ffix <- if (!Frand) exp(dat$truth$logF) else NULL
f <- make_nll(dat, form, Frand, Ffix); p <- init_par(dat, form, Frand, truth = TRUE)
R$build <- tm(obj <- MakeADFun(f, p, random = random_names(form, Frand), silent = TRUE)); r <- obj$env$random; k <- length(r); R$k <- k; R$n_fixed <- length(obj$par); R$hwm_build <- hwm()
tp <- tempfile(); sink(tp); RTMB::GetTape(obj)$print(); sink(); R$tape_lines <- length(readLines(tp)) - 1L; unlink(tp); logm("built %.1fs k=%d fixed=%d tape %d", R$build, k, R$n_fixed, R$tape_lines)
theta <- obj$par; true <- obj$env$last.par[r]; p0 <- obj$env$last.par
R$hess_first <- tm(H <- obj$env$spHess(p0, random = TRUE)); R$hwm_hess <- hwm(); R$hess_class <- class(H)[1]; R$nnz_lower <- length(H@x)
Hs <- Matrix::forceSymmetric(H, "L"); R$nnz_full <- Matrix::nnzero(Hs); R$density <- R$nnz_full / k^2
tr <- as(Hs, "TsparseMatrix"); R$bandwidth <- max(abs(tr@i - tr@j)); R$dim <- dim(H)
logm("first Hessian %.1fs class %s nnz(lower) %d density %.4f bandwidth(natural order) %d", R$hess_first, R$hess_class, R$nnz_lower, R$density, R$bandwidth); sv()
if (T == 256 && comp == 1) { png(file.path(here, "output", paste0("sparsity-", form, "-F", as.integer(Frand), ".png")), 800, 800); print(Matrix::image(Hs != 0, main = sprintf("%s, T=256, k=%d, density %.3f", form, k, R$density), sub = "")); dev.off() }
nh <- if (R$hess_first < 60) 3L else if (R$hess_first < 400) 2L else 1L
R$hess_steady <- median(sapply(seq_len(nh), function(i) { pp <- p0; pp[r] <- pp[r] + rnorm(k, 0, 1e-4); tm(obj$env$spHess(pp, random = TRUE)) })); logm("steady Hessian %.2fs", R$hess_steady); sv()
if (form == "cur" && T >= 2000 && Sys.getenv("FULL") != "1") { R$stopped_after_steady_hessian <- TRUE; R$hwm_end <- hwm(); R$load_end <- load1(); sv(); logm("stopped after steady Hessian (inner solve and outer steps would exceed the time budget)"); quit(save = "no") }
fr <- environment(obj$fn); fr$inner.control$trace <- 1
inner <- function(start) { obj$env$last.par[r] <- start; obj$env$last.par.best[r] <- start; out <- character()
  t <- tm(out <- capture.output(v <- try(obj$fn(theta), silent = TRUE))); list(its = sum(grepl("^iter:", out)), sec = t, value = if (inherits(v, "try-error")) NA_real_ else v, err = inherits(v, "try-error")) }
R$inner_true <- inner(true); logm("inner from truth: %d its %.1fs val %.2f", R$inner_true$its, R$inner_true$sec, R$inner_true$value)
mode <- obj$env$last.par[r]
# Cholesky factor created by TMB's Newton: class, nnz, fill-in
L <- obj$env$L.created.by.newton; if (!is.null(L)) { R$chol_class <- class(L)[1]; R$chol_nnz <- length(L@x); R$chol_super <- isTRUE(L@type[1] == 1); R$chol_perm_len <- length(L@perm)
  R$fill_in <- R$chol_nnz / R$nnz_lower; logm("Cholesky class %s nnz(L) %d (lower H nnz %d; ratio %.2f) super=%s", R$chol_class, R$chol_nnz, R$nnz_lower, R$fill_in, R$chol_super) }
sv()
init <- init_par(dat, form, Frand, truth = FALSE); obj$env$last.par[r] <- unlist(init[names(init) %in% random_names(form, Frand)]); obj$env$last.par.best[r] <- obj$env$last.par[r]
out <- character(); t <- tm(out <- capture.output(v <- try(obj$fn(theta), silent = TRUE)))
R$inner_init <- list(its = sum(grepl("^iter:", out)), sec = t, value = if (inherits(v, "try-error")) NA_real_ else v, err = inherits(v, "try-error")); logm("inner from default init: %d its %.1fs val %.2f err %s", R$inner_init$its, t, R$inner_init$value, R$inner_init$err)
fr$inner.control$trace <- 0
if (R$inner_init$err) { obj$env$last.par[r] <- mode; obj$env$last.par.best[r] <- mode; invisible(obj$fn(theta)) }
ft <- c(); gt <- c()
for (i in 1:nreps) { th <- theta + rnorm(length(theta), 0, 1e-3); a1 <- tm(obj$fn(th)); a2 <- tm(g <- obj$gr(th)); ft <- c(ft, a1); gt <- c(gt, a2); logm("outer %d: fn %.1fs gr %.1fs", i, a1, a2)
  if (a1 + a2 > 600 && i >= 1) break; if (i == 2 && a1 + a2 > 300) break }
R$fn_times <- ft; R$gr_times <- gt; R$fn_median <- median(ft); R$gr_median <- median(gt); R$outer_median <- median(ft + gt)
R$hwm_end <- hwm(); R$load_end <- load1(); R$session <- paste(R.version.string, "RTMB", packageVersion("RTMB"), "TMB", packageVersion("TMB")); sv(); logm("done")
