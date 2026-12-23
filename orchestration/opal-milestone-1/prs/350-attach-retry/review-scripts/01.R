lib <- commandArgs(TRUE)[1]
library(opal, lib.loc = lib)
cat("opal from", lib, "\n")
inputs <- opaka_quickstart_inputs()
x <- opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")
t0 <- proc.time()[[3]]
f <- opal_fit(x, check = FALSE)
cat("plain fit objective", format(f$fit$opt$objective, digits=12), "time", proc.time()[[3]]-t0, "\n")
saveRDS(f, file.path("/tmp/rv", paste0("fit-", basename(lib), ".rds")))
# forced failure: inner newton limited to 1 iteration via makeadfun_args
for (mx in c(1L, 2L, 3L)) {
  y <- opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y",
                makeadfun_args = list(inner.control = list(maxit = mx)))
  r <- tryCatch(withCallingHandlers(opal_fit(y, check = FALSE),
     message = function(m) {cat("MSG:", conditionMessage(m)); invokeRestart("muffleMessage")}),
     error = function(e) e)
  if (inherits(r, "error")) cat("maxit", mx, "ERROR:", conditionMessage(r), "\n") else
    cat("maxit", mx, "objective", format(r$fit$opt$objective, digits=12), "\n")
}
