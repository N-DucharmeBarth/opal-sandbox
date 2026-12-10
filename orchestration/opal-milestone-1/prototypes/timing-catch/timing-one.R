# Time one case in a fresh process (as ../partition-axis/timing-one.R: warm-up,
# gc, medians of repeated samples; RTMB tape counters; peak RSS).
# Usage: Rscript --no-init-file timing-one.R out.csv part=K name=tuna P=2 key=val ...
args <- commandArgs(TRUE)
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1]))), "common.R"))
out <- args[1]; spec <- parse_spec(args[-1])
hwm <- function() {
  x <- grep("^VmHWM", readLines("/proc/self/status"), value = TRUE)
  as.numeric(gsub("[^0-9]", "", x)) * 1024
}
med_time <- function(expr_fun, min_reps, min_time, gc_each = FALSE) {
  t0 <- proc.time()[["elapsed"]]; expr_fun()
  one <- max(proc.time()[["elapsed"]] - t0, 1e-4)
  k <- if (gc_each) 1L else max(1L, ceiling(0.02 / one))
  if (gc_each && one > 20) min_reps <- 3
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
cs <- build_case(spec)
cfg <- cs$cfg; dat <- cs$dat; par <- make_par(cfg)
hwm0 <- hwm()
invisible(gc(FALSE))
b <- med_time(function() make_obj(cfg, dat, par, cs$runner),
              min_reps = if (cfg$name == "tuna") 5 else 10, min_time = 3, gc_each = TRUE)
obj <- make_obj(cfg, dat, par, cs$runner)
x <- obj$par
xs <- list(x, x * (1 + 1e-9) + 1e-12); j <- 0L
nxt <- function() { j <<- j + 1L; xs[[j %% 2L + 1L]] }
f <- med_time(function() obj$fn(nxt()), 30, 2)
g <- med_time(function() obj$gr(nxt()), 30, 2)
info <- .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)
g1 <- function(k) if (is.null(spec[[k]])) NA else spec[[k]]
row <- data.frame(part = spec$part, config = cfg$name, P = cfg$P,
  frac_mode = g1("frac_mode"), frac_method = g1("frac_method"),
  kprod = cfg$kprod, move = cfg$move, catch = g1("catch"), npulse = g1("npulse"),
  newton_k = g1("newton_k"), comp_type = g1("comp_type"),
  n_versions = length(cfg$vers), n_par = length(x), objective = obj$fn(x),
  build_s = b[["median"]], build_n = b[["n"]],
  fn_ms = 1000 * f[["median"]], fn_n = f[["n"]], fn_mad_ms = 1000 * f[["mad"]],
  gr_ms = 1000 * g[["median"]], gr_n = g[["n"]], gr_mad_ms = 1000 * g[["mad"]],
  tape_opstack = info$opstack_size, tape_values = info$values_size,
  tape_inputs = info$inputs_size,
  peak_rss_mb = hwm() / 2^20, base_rss_mb = hwm0 / 2^20)
suppressWarnings(write.table(row, out, sep = ",", row.names = FALSE,
                             col.names = !file.exists(out), append = TRUE))
print(row)
