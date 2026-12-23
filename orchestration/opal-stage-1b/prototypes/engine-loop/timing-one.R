# Time one model x engine in a fresh process (method of the milestone-1
# partition-axis prototype, after opal's helper-benchmark.R: warm up, gc,
# medians of repeated samples; RTMB's tape counters from InfoADFunObject;
# peak RSS from /proc).
# Usage: Rscript --no-init-file timing-one.R <model> <engine> <rep> <out.csv>
#   engine: opal | p1_batched | p1_event
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine-loop.R"))
model <- args[1]; engine <- args[2]; rep <- as.integer(args[3]); out <- args[4]
inp <- p1_inputs(model)
hwm <- function() {
  x <- grep("^VmHWM", readLines("/proc/self/status"), value = TRUE)
  as.numeric(gsub("[^0-9]", "", x)) * 1024
}
med_time <- function(expr_fun, min_reps, min_time, gc_each = FALSE) {
  t0 <- proc.time()[["elapsed"]]; expr_fun()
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
# Build: event-list construction (plain R) is timed separately and also
# included in build_s for the p1 engines (it is part of what setup/build costs).
ev_s <- NA
if (engine != "opal") {
  ev_s <- med_time(function() p1_data(inp$data, sub("p1_", "", engine)), 5, 1)[["median"]]
}
b <- med_time(function() p1_obj(inp, engine), min_reps = 5, min_time = 3, gc_each = TRUE)
obj <- p1_obj(inp, engine)
x <- obj$par
xs <- list(x, x * (1 + 1e-9) + 1e-12); j <- 0L
nxt <- function() { j <<- j + 1L; xs[[j %% 2L + 1L]] }
f <- med_time(function() obj$fn(nxt()), 30, 2)
g <- med_time(function() obj$gr(nxt()), 30, 2)
info <- .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)
row <- data.frame(model = model, engine = engine, rep = rep, n_par = length(x),
  objective = obj$fn(x),
  build_s = b[["median"]], build_n = b[["n"]], events_s = ev_s,
  fn_ms = 1000 * f[["median"]], fn_n = f[["n"]], fn_mad_ms = 1000 * f[["mad"]],
  gr_ms = 1000 * g[["median"]], gr_n = g[["n"]], gr_mad_ms = 1000 * g[["mad"]],
  tape_opstack = info$opstack_size, tape_values = info$values_size,
  tape_inputs = info$inputs_size, peak_rss_mb = hwm() / 2^20)
suppressWarnings(write.table(row, out, sep = ",", row.names = FALSE,
  col.names = !file.exists(out), append = TRUE))
print(row)
