# Task 2 follow-up: the joint objective at theta* (the warm-started Laplace optimum) with the random effects at their configured start (0).
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
source("/home/user/work/ref/io-yft-re-mcmc/scripts/00-setup.R"); OUT <- file.path(EVD, "output")  # 00-setup.R sets OUT to the run directory
w <- readRDS(file.path(REF, "02b-re-warm.rds")); sdr <- readRDS(file.path(REF, "02b-re-warm-sd.rds"))
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
oj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = NULL, silent = TRUE)
nm <- names(oj$par); stopifnot(identical(nm[nm != "rdev_y"], w$par_names)); u <- which(nm == "rdev_y")
p <- oj$par; p[-u] <- w$opt$par; p[u] <- 0
cat("joint objective at theta*, rdev = 0:", oj$fn(p), "\n")
p2 <- sdr$par; names(p2) <- nm; cat("joint objective at theta*, rdev = modes:", oj$fn(p2), "\n")
# scan: scale the modes toward 0
for (s in c(0, 0.25, 0.5, 0.75, 1)) { q <- p2; q[u] <- s * p2[u]; cat(sprintf("rdev = %.2f x modes: joint objective %s\n", s, format(oj$fn(q), digits = 10))) }
# which fixed parameter makes it non-finite: replace theta* parameters one block at a time by the default start
d <- oj$par; d[u] <- 0; cat("default start joint:", oj$fn(d), "\n")
rep <- oj$report(p); cat("report names:", paste(names(rep), collapse = " "), "\n")
for (n in c("B", "SSB", "biomass", "spawning_biomass", "depletion", "nll", "catch_pred")) if (!is.null(rep[[n]])) { v <- rep[[n]]; cat(n, " non-finite:", sum(!is.finite(v)), " of ", length(v), " range", range(v[is.finite(v)]), "\n") }
nf <- sapply(rep, function(v) if (is.numeric(v)) sum(!is.finite(v)) else NA); print(nf[!is.na(nf) & nf > 0])
g <- oj$gr(p); cat("joint gradient non-finite at theta*, u=0:", sum(!is.finite(g)), "\n")
