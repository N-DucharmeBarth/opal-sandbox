# Interleaved same-process A/B of obj$fn and obj$gr for the three engines
# (microbenchmark, random order, alternating two nearby points so obj$fn's
# cache is never hit). Complements timing-one.R, whose per-process medians
# carry +-50% run-to-run noise at these millisecond scales.
# Usage: Rscript --no-init-file ab-runtime.R <model> <out.csv>
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine-loop.R"))
suppressPackageStartupMessages(library(microbenchmark))
model <- args[1]; out <- args[2]
inp <- p1_inputs(model)
o <- list(opal = p1_obj(inp, "opal"), p1_batched = p1_obj(inp, "p1_batched"),
          p1_event = p1_obj(inp, "p1_event"))
x <- o$opal$par
xs <- list(x, x * (1 + 1e-9) + 1e-12)
cnt <- c(opal = 0L, p1_batched = 0L, p1_event = 0L)
nx <- function(e) { cnt[[e]] <<- cnt[[e]] + 1L; xs[[cnt[[e]] %% 2L + 1L]] }
for (e in names(o)) for (i in 1:20) { o[[e]]$fn(nx(e)); o[[e]]$gr(nx(e)) }
n <- if (model == "opaka") 2000L else 300L
mb_fn <- microbenchmark(opal = o$opal$fn(nx("opal")), p1_batched = o$p1_batched$fn(nx("p1_batched")),
                        p1_event = o$p1_event$fn(nx("p1_event")), times = n)
mb_gr <- microbenchmark(opal = o$opal$gr(nx("opal")), p1_batched = o$p1_batched$gr(nx("p1_batched")),
                        p1_event = o$p1_event$gr(nx("p1_event")), times = n)
s <- function(mb, what) {
  d <- aggregate(time ~ expr, data = as.data.frame(mb), FUN = function(t)
    c(median = median(t), q25 = quantile(t, 0.25)[[1]], q75 = quantile(t, 0.75)[[1]]) / 1e6)
  d <- data.frame(model = model, call = what, engine = as.character(d$expr), d$time, n = n)
  d$ratio_to_opal <- d$median / d$median[d$engine == "opal"]
  d
}
res <- rbind(s(mb_fn, "fn"), s(mb_gr, "gr"))
print(res, digits = 3)
suppressWarnings(write.table(res, out, sep = ",", row.names = FALSE,
  col.names = !file.exists(out), append = TRUE))
