# Claim 7: the fast Laplace driver comparisons, from the stored outputs (engine-validation t1-*.rds, io-yft run 02b).
source("00-common.R")
o <- file.path(EV, "output"); rd <- function(f) readRDS(file.path(o, f))
row <- function(lab, x) cat(sprintf("%-22s finished %-5s iter %4s gr %4s fn %4s %7.0f s  objective %.6f  conv %s  load %s\n", lab, x$finished %||% TRUE,
  x$iter %||% x$iterations %||% NA, x$ng %||% NA, x$nf %||% NA, x$sec, x$objective, x$msg %||% x$opt$message %||% "", format(x$load %||% NA, digits = 2)))
a <- readRDS(file.path(IO, "02b-re-warm.rds")); row("io-yft a (run)", list(iter = a$opt$iterations, ng = a$ng, nf = a$nf, sec = a$sec, objective = a$opt$objective, msg = a$opt$message))
for (m in c("io-yft", "opaka", "npo-swo", "epo-bet")) for (v in c("a", "b", "c", "d")) { f <- sprintf("t1-%s-%s.rds", m, v); if (file.exists(file.path(o, f))) row(paste(m, v), rd(f)) }
# EPO bigeye: (d) against (b): objective gap, final gradient of (d), parameter distance in units of the penalised SE
d <- rd("t1-epo-bet-d.rds"); b <- rd("t1-epo-bet-b.rds")
cat(sprintf("EPO (d) - (b) objective %.4f; (d) final max|gr| %.3g; trace of (d): last 5 best %s\n", d$objective - b$objective, d$trace[nrow(d$trace), "maxgr"],
  paste(sprintf("%.4f", tail(d$trace[, "best"], 5)), collapse = " ")))
cat(sprintf("EPO (d) objective change over its last 20 gradient calls: %.4f\n", d$trace[nrow(d$trace) - 20, "best"] - d$trace[nrow(d$trace), "best"]))
# io-yft run (a) bounds: the run matched bounds by unexpanded names; how many parameters had finite bounds?
m <- io_pen(); nm <- a$par_names; lo <- m$bounds$lower[match(nm, names(m$bounds$lower))]
cat(sprintf("io-yft run (a): %d of %d fixed parameters had a finite bound (matched by unexpanded names); (d): %d of %d\n", sum(is.finite(lo)), length(nm),
  sum(is.finite(rd("t1-io-yft-d.rds")$bounds$lower)), length(nm)))
cat(sprintf("io-yft (a) vs (d): max |par diff| %.2e, objective diff %.2e\n", max(abs(a$opt$par - rd("t1-io-yft-d.rds")$par)), a$opt$objective - rd("t1-io-yft-d.rds")$objective))
