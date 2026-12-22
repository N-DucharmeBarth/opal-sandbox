# (a) Does the patch's class guard see the observation vector as "osa" during each tape-based OSA method?
# Calls RTMB::oneStepPredict directly on opal_rtmb() (opal_osa hard-codes oneStepGeneric, so the other methods are forced here).
# Z_CASE = DM | MN0 (default DM). Patched library, option on vs off, same parameters. Wraps .opal_skip_zero_cells to log what it sees.
Sys.setenv(Z_LIB = "/home/user/z-lib-patched")
source("/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/00-common.R")
CASE <- Sys.getenv("Z_CASE", "DM")
o <- readRDS(file.path(CACHE, paste0("opt-", CASE, ".rds")))
orig <- get(".opal_skip_zero_cells", asNamespace("opal"))
log <- new.env(); log$calls <- character(); log$res <- logical()
wrapped <- function(obs_i) { r <- orig(obs_i); log$calls <- c(log$calls, paste(class(obs_i), collapse = "/")); log$res <- c(log$res, r); r }
ns <- asNamespace("opal"); unlockBinding(".opal_skip_zero_cells", ns); assign(".opal_skip_zero_cells", wrapped, ns)
obsname <- if (CASE == "DM") "lf_obs_ints" else "lf_obs_flat"
x <- build_x(CASE, io_yft_parameters); x <- opal_attach_fit(x, opt = list(par = o$par, objective = o$objective, convergence = 0L, message = "fixed"), check = FALSE)
nrows <- 2L; sub <- 1:(39 * nrows)    # first two composition rows (observation indices are cells)
cat("zero cells in subset:", sum(case_data(CASE)[[obsname]][sub] == 0), "of", length(sub), "\n")
# discrete = TRUE is refused by RTMB for the Gaussian methods ("not for discrete observations"); they are forced with discrete = FALSE
# (counts treated as continuous), which is what a user or a later opal would have to do. "cdf" is RTMB's CDF-based method.
methods <- list(oneStepGeneric = list(discrete = TRUE, range = c(0, Inf)),
                oneStepGaussian = list(discrete = FALSE), fullGaussian = list(discrete = FALSE),
                oneStepGaussianOffMode = list(discrete = FALSE), cdf = list(discrete = TRUE))
for (m in c("oneStepGaussian", "fullGaussian")) methods[[paste0(m, "_discrete")]] <- list(discrete = TRUE)
res <- list()
for (m in names(methods)) for (opt_on in c(FALSE, TRUE)) {
  options(opal.skip_zero_cells = opt_on); log$calls <- character(); log$res <- logical()
  obj <- opal_rtmb(x, fresh = TRUE)
  mm <- sub("_discrete$", "", m); set.seed(1)   # discrete PIT is randomised: same seed with and without the option
  t <- system.time(r <- tryCatch(do.call(RTMB::oneStepPredict, c(list(obj = obj, observation.name = obsname, method = mm, subset = sub, seed = NULL, trace = FALSE), methods[[m]])),
                       error = function(e) conditionMessage(e)))[[3]]
  key <- paste(m, if (opt_on) "on" else "off")
  res[[key]] <- list(method = m, option = opt_on, ok = is.data.frame(r), msg = if (is.character(r)) r else NA_character_,
    residual = if (is.data.frame(r)) r$residual else NULL, guard_classes = table(log$calls), guard_true = sum(log$res), guard_calls = length(log$res), sec = t)
  cat(sprintf("%-26s opt=%-5s ok=%s guard calls %d, TRUE %d, classes: %s %s [%.0fs]\n", m, opt_on, res[[key]]$ok, length(log$res), sum(log$res),
              paste(names(res[[key]]$guard_classes), res[[key]]$guard_classes, collapse = "; "), if (is.character(r)) substr(r, 1, 100) else "", t)); flush.console()
}
saveRDS(res, file.path(OUT, paste0("04-guard-probe-", CASE, ".rds")))
for (m in names(methods)) { a <- res[[paste(m, "off")]]; b <- res[[paste(m, "on")]]
  if (a$ok && b$ok) cat(sprintf("%-26s max|resid on - off| = %.3e (n=%d, finite %d)\n", m, max(abs(a$residual - b$residual), na.rm = TRUE), length(a$residual), sum(is.finite(a$residual)))) }
