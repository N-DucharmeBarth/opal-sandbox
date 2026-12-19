suppressPackageStartupMessages(library(opal, lib.loc = "/tmp/lib-pr"))
f <- readRDS("/tmp/rv/fit-lib-pr.rds"); g <- readRDS("/tmp/rv/fit-opaka-retried.rds")
osa_cpue <- function(x) { obj <- opal_rtmb(x, fresh = TRUE); n <- nrow(x$data$cpue_data)
  t0 <- proc.time()[[3]]
  r <- RTMB::oneStepPredict(obj, observation.name = "cpue_log_obs", method = "oneStepGeneric",
        discrete = FALSE, subset = 1:3, seed = NULL, trace = FALSE)$residual
  cat(" (", round(proc.time()[[3]] - t0, 1), "s)"); r }
a <- osa_cpue(f); b <- osa_cpue(g)
cat("\nCPUE OSA residuals n =", length(a), " max |diff| =", max(abs(a - b)), " max rel =", max(abs(a - b) / abs(a)), "\n")
print(head(cbind(plain = a, retried = b)))
