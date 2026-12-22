# Equality of objective and gradient: p1_model (batched and per-event
# compositions) against opal_model, at the start values, a perturbed point and
# the optimum of opal_model.
# Usage: Rscript --no-init-file equality.R <model> <out.csv>
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine-loop.R"))
model <- args[1]; out <- args[2]
inp <- p1_inputs(model)
objs <- list(opal = p1_obj(inp, "opal"), p1_batched = p1_obj(inp, "p1_batched"),
             p1_event = p1_obj(inp, "p1_event"))
x0 <- objs$opal$par
set.seed(1)
pts <- list(start = x0, perturbed = x0 + rnorm(length(x0), 0, 0.02))
if (model == "opaka" || Sys.getenv("P1_FIT") == "true") {
  o <- objs$opal
  t0 <- proc.time()[[3]]
  opt <- nlminb(x0, o$fn, o$gr, control = list(eval.max = 10000, iter.max = 10000))
  opt <- nlminb(opt$par, o$fn, o$gr, control = list(eval.max = 10000, iter.max = 10000))
  cat("fit:", opt$message, "obj", opt$objective, "max|gr|", max(abs(o$gr(opt$par))),
      "time", proc.time()[[3]] - t0, "s\n")
  pts$optimum <- opt$par
}
rows <- list()
for (pn in names(pts)) {
  x <- pts[[pn]]
  f0 <- objs$opal$fn(x); g0 <- as.vector(objs$opal$gr(x))
  for (en in c("p1_batched", "p1_event")) {
    f1 <- objs[[en]]$fn(x); g1 <- as.vector(objs[[en]]$gr(x))
    rel <- abs(g1 - g0) / pmax(abs(g0), 1e-300)
    rows[[length(rows) + 1]] <- data.frame(model = model, point = pn, engine = en,
      n_par = length(x), nll_opal = f0, nll_p1 = f1, nll_abs_diff = abs(f1 - f0),
      nll_rel_diff = abs(f1 - f0) / abs(f0),
      gr_max_abs_diff = max(abs(g1 - g0)), gr_max_rel_diff = max(rel[abs(g0) > 0]),
      gr_max_abs = max(abs(g0)), gr_n_differ = sum(g1 != g0),
      finite = is.finite(f1) && all(is.finite(g1)))
  }
}
res <- do.call(rbind, rows)
print(res, digits = 4)
suppressWarnings(write.table(res, out, sep = ",", row.names = FALSE,
  col.names = !file.exists(out), append = TRUE))
