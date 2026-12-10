# Time one configuration x form x variant in a fresh process (opal's
# helper-benchmark.R approach: warm up, gc, median of repeated runs; RTMB's
# native tape counters from InfoADFunObject; peak RSS from /proc).
# Usage: Rscript --no-init-file timing-one.R <config> <P> <form> <variant> <out.csv>
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine.R"))
cfg <- make_config(args[1], as.integer(args[2]))
form <- args[3]; variant <- args[4]; out <- args[5]
dat <- make_data(cfg)
par <- make_par(cfg)
hwm <- function() {
  x <- grep("^VmHWM", readLines("/proc/self/status"), value = TRUE)
  as.numeric(gsub("[^0-9]", "", x)) * 1024
}
# Median time per call. Each sample times k calls (k chosen so a sample takes
# >= 20 ms; proc.time() resolves 1 ms), samples repeated until both min_reps
# and min_time are reached.
med_time <- function(expr_fun, min_reps, min_time, gc_each = FALSE) {
  t0 <- proc.time()[["elapsed"]]; expr_fun()  # warm-up and calibration
  one <- max(proc.time()[["elapsed"]] - t0, 1e-4)
  k <- if (gc_each) 1L else max(1L, ceiling(0.02 / one))
  invisible(gc(FALSE))
  times <- numeric(0)
  while (length(times) < min_reps || sum(times) * k < min_time) {
    if (gc_each) invisible(gc(FALSE))
    t0 <- proc.time()[["elapsed"]]
    for (i in seq_len(k)) expr_fun()
    times <- c(times, (proc.time()[["elapsed"]] - t0) / k)
    if (length(times) >= 300) break
  }
  c(median = median(times), n = length(times) * k, mad = mad(times))
}
hwm0 <- hwm()
# build
invisible(gc(FALSE))
b <- med_time(function() make_obj(cfg, dat, form, variant, par),
              min_reps = if (cfg$name == "tuna") 5 else 10, min_time = 3, gc_each = TRUE)
obj <- make_obj(cfg, dat, form, variant, par)
x <- obj$par
# obj$fn caches the last point, so alternate between two nearby points.
xs <- list(x, x * (1 + 1e-9) + 1e-12); j <- 0L
nxt <- function() { j <<- j + 1L; xs[[j %% 2L + 1L]] }
f <- med_time(function() obj$fn(nxt()), 30, 2)
g <- med_time(function() obj$gr(nxt()), 30, 2)
info <- .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)
# history built on request after the fit: one plain-R run of the S1 engine
hr <- if (variant == "S0" && form %in% c("A", "F")) {
  pl <- obj$env$parList(x)
  med_time(function() run_engine(pl, dat, cfg, form, "S1", report = TRUE), 5, 1)
} else c(median = NA, n = NA, mad = NA)
row <- data.frame(config = cfg$name, P = cfg$P, nsex = cfg$nsex, narea = cfg$narea,
  form = form, variant = variant, n_par = length(x), objective = obj$fn(x),
  build_s = b[["median"]], build_n = b[["n"]],
  fn_ms = 1000 * f[["median"]], fn_n = f[["n"]], fn_mad_ms = 1000 * f[["mad"]],
  gr_ms = 1000 * g[["median"]], gr_n = g[["n"]], gr_mad_ms = 1000 * g[["mad"]],
  tape_opstack = info$opstack_size, tape_values = info$values_size,
  tape_inputs = info$inputs_size,
  peak_rss_mb = hwm() / 2^20, base_rss_mb = hwm0 / 2^20,
  history_on_request_ms = 1000 * hr[["median"]])
suppressWarnings(write.table(row, out, sep = ",", row.names = FALSE, col.names = !file.exists(out), append = TRUE))
print(row)
