# Task 2 follow-up: where the joint objective is non-finite at theta* with zero deviations, and whether starting the inner solve
# at the penalised fit's deviations (as a "penalised first" default would configure) removes the failure.
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
source("/home/user/work/ref/io-yft-re-mcmc/scripts/00-setup.R"); OUT <- file.path(EVD, "output")  # 00-setup.R sets OUT to the run directory
w <- readRDS(file.path(REF, "02b-re-warm.rds")); sdr <- readRDS(file.path(REF, "02b-re-warm-sd.rds")); m <- model_inputs("io-yft")
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
# (1) without compositions and index: is the dynamics itself non-finite at theta*, u = 0?
d0 <- x$data; d0$lf_switch <- 0L; d0$cpue_switch <- 0L
oj <- RTMB::MakeADFun(func = cmb(opal_model, d0), parameters = x$parameters, map = x$map, random = NULL, silent = TRUE)
nm <- names(oj$par); u <- which(nm == "rdev_y"); p <- oj$par; p[-u] <- w$opt$par; p[u] <- 0
cat("no-LF no-index joint objective at theta*, u = 0:", format(oj$fn(p), digits = 8), "\n")
rep0 <- tryCatch(oj$report(p), error = function(e) NULL); if (!is.null(rep0)) { cat("report fields:", paste(names(rep0), collapse = " "), "\n"); for (n in names(rep0)) { v <- rep0[[n]]; if (is.numeric(v)) cat(sprintf("  %-22s non-finite %d of %d; range of finite: %s\n", n, sum(!is.finite(v)), length(v), paste(signif(range(v[is.finite(v)]), 4), collapse = " .. "))) } }
p[u] <- sdr$par[u]; rep1 <- tryCatch(oj$report(p), error = function(e) NULL)
if (!is.null(rep0) && !is.null(rep1)) for (n in intersect(names(rep0), names(rep1))) { a <- rep0[[n]]; b <- rep1[[n]]; if (is.numeric(a) && length(a) == length(b) && sum(!is.finite(a)) > 0) { i <- which(!is.finite(a)); cat(sprintf("  %s: first non-finite index %d (of %d), same entry at the modes: %s\n", n, i[1], length(a), format(b[i[1]]))) } }
# (2) inner start at the penalised fit's deviations
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE); env <- obj$env; r <- env$random
pen_dev <- m$parameters$rdev_y; cat("penalised-fit deviations range:", range(pen_dev), " length", length(pen_dev), "\n")
st <- env$last.par.best; st[r] <- pen_dev; env$last.par.best[] <- st; env$last.par[] <- st; env$value.best <- Inf
t <- system.time(v <- as.numeric(obj$fn(w$opt$par)))[[3]]; cat(sprintf("Laplace objective at theta*, inner start = penalised deviations: %s (%.1f s); reference 12429.264473\n", format(v, digits = 10), t))
# (3) the same at the default start's penalised-fit: start at pen deviations scaled
for (s in c(0.5)) { st[r] <- s * pen_dev; env$last.par.best[] <- st; env$last.par[] <- st; env$value.best <- Inf; t <- system.time(v <- as.numeric(obj$fn(w$opt$par)))[[3]]; cat(sprintf("  inner start = %.1f x penalised deviations: %s (%.1f s)\n", s, format(v, digits = 10), t)) }
