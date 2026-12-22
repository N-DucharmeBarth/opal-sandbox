# Task 1: delta path. Run with the patched engine copy.
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); opt <- x$fit$opt; res <- list()

# --- baseline runtime (no extras): the stock four ADREPORT series
t_tape0 <- tm(obj0 <- opal:::.opal_obj_make_runtime(x))
res$tape_base_sec <- attr(t_tape0, "sec")
par <- opt$par
fn0 <- obj0$fn(par); gr0 <- obj0$gr(par)
res$fn_eval_sec <- median(replicate(200, system.time(obj0$fn(par))[["elapsed"]]))
res$gr_eval_sec <- median(replicate(50, system.time(obj0$gr(par))[["elapsed"]]))
res$hess_sec <- attr(tm(H <- optimHess(par, obj0$fn, obj0$gr)), "sec")
cat(sprintf("tape %.1fs  fn %.4fs  gr %.4fs  optimHess %.1fs\n", res$tape_base_sec, res$fn_eval_sec, res$gr_eval_sec, res$hess_sec))

# --- sdreport on the stock series, hessian recomputed vs reused
res$sd_base_recompute_sec <- attr(tm(sd0 <- sdreport(obj0, par.fixed = par)), "sec")
res$sd_base_reuse_sec <- attr(tm(sd0b <- sdreport(obj0, par.fixed = par, hessian.fixed = H)), "sec")
n_base <- length(sd0$value)
cat(sprintf("base series: %d values; sdreport recompute %.1fs, reuse %.1fs\n", n_base, res$sd_base_recompute_sec, res$sd_base_reuse_sec))

# --- post-fit route: copy with extra outputs, rebuild at stored parameters
extras <- list(
  recruitment = list(recruitment = TRUE),
  numbers_all = list(numbers = TRUE),
  numbers_range = list(age_range = c(4L, 10L)),      # ages 4-10 (indices), all years
  vuln_f1 = list(vuln_fishery = 1L)
)
rows <- list(); keep <- list()
for (nm in names(extras)) {
  x2 <- x; x2$data$report_extra <- extras[[nm]]
  guard_hash <- identical(config_hash(x2), config_hash(x))
  t_tape <- tm(o2 <- opal:::.opal_obj_make_runtime(x2))   # includes the stored-objective check
  same_fn <- identical(as.numeric(o2$fn(par)), as.numeric(fn0))
  gr_diff <- max(abs(o2$gr(par) - gr0))
  t_re <- tm(s_re <- sdreport(o2, par.fixed = par, hessian.fixed = H))
  t_rc <- tm(s_rc <- sdreport(o2, par.fixed = par))
  n_new <- length(s_re$value) - n_base
  keep[[nm]] <- list(sd = s_re, n_new = n_new)
  rows[[nm]] <- data.frame(extra = nm, n_values = n_new, hash_same = guard_hash,
    tape_sec = attr(t_tape, "sec"), fn_identical = same_fn, gr_maxabsdiff = gr_diff,
    sdrep_reuse_sec = attr(t_re, "sec"), sdrep_recompute_sec = attr(t_rc, "sec"),
    max_est_diff_recompute_vs_reuse = max(abs(s_re$value - s_rc$value)),
    max_se_diff_recompute_vs_reuse = max(abs(s_re$sd - s_rc$sd), na.rm = TRUE))
  cat(sprintf("%-14s n=%5d  tape %.1fs  sdrep reuse %.1fs  recompute %.1fs  fn identical %s  gr diff %.1e\n",
      nm, n_new, attr(t_tape, "sec"), attr(t_re, "sec"), attr(t_rc, "sec"), same_fn, gr_diff))
}
res$post_fit <- do.call(rbind, rows)

# --- all extras together (one rebuild): total cost
x3 <- x; x3$data$report_extra <- list(recruitment = TRUE, numbers = TRUE, age_range = c(4L, 10L), vuln_fishery = 1L)
res$all_tape_sec <- attr(tm(o3 <- opal:::.opal_obj_make_runtime(x3)), "sec")
res$all_sd_reuse_sec <- attr(tm(s3 <- sdreport(o3, par.fixed = par, hessian.fixed = H)), "sec")
res$all_n_values <- length(s3$value)
cat(sprintf("all extras: %d values total, tape %.1fs, sdreport(reuse) %.1fs\n", length(s3$value), res$all_tape_sec, res$all_sd_reuse_sec))

# --- build with the reports on from the start (initial parameters), evaluated at the optimum
x_start <- x3; x_start$fit <- opal:::.opal_fit_empty(); x_start$build <- NULL
o_start <- opal:::.opal_obj_make_runtime(x_start, check = FALSE)
stopifnot(identical(names(o_start$par), names(par)))
fn_start <- o_start$fn(par)
s_start <- sdreport(o_start, par.fixed = par, hessian.fixed = H)
res$from_start <- list(fn_diff = abs(fn_start - fn0),
  max_est_diff = max(abs(s_start$value - s3$value)), max_se_diff = max(abs(s_start$sd - s3$sd)))
print(res$from_start)

# --- guard: changed prior must be refused (hash), and, with the hash skipped, caught by the objective check
guard <- function(x_new, x_fit) {
  if (!identical(config_hash(x_new), config_hash(x_fit))) return("refused: configuration hash differs (outside `outputs`)")
  o <- tryCatch(opal:::.opal_obj_make_runtime(x_new), error = function(e) e)
  if (inherits(o, "error")) return(paste("refused: objective check:", conditionMessage(o)))
  "accepted"
}
xp <- x3; xp$data$priors$log_B0$par2 <- 0.5              # tighter prior on log_B0
xl <- x3; xl$data$lambdas$lf[1] <- 2                       # changed likelihood weight
res$guard <- c(outputs_only = guard(x3, x),
               changed_prior = guard(xp, x), changed_lambda = guard(xl, x))
# hash deliberately skipped: objective check alone
objcheck <- function(x_new) { o <- tryCatch(opal:::.opal_obj_make_runtime(x_new), error = function(e) e)
  if (inherits(o, "error")) conditionMessage(o) else "accepted" }
res$objective_check_only <- c(changed_prior = objcheck(xp), changed_lambda = objcheck(xl))
print(res$guard); print(res$objective_check_only)
saveRDS(res, file.path(OUT, "01-delta-path.rds"))
saveRDS(list(H = H, par = par), file.path(OUT, "hessian.rds"))
