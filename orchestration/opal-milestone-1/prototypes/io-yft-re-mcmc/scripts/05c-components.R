# Task 5 (tape breakdown): switch likelihood parts off via the data switches (local only), fixed-effect model.
source("/home/user/work/s/00-setup.R")
x0 <- opal_obj(suppressWarnings(opal_setup(cfg1)))
med <- function(f, n = 20) median(replicate(n, system.time(f())[[3]]))
variants <- list(dynamics_only = c(cpue = 0, lf = 0), plus_cpue = c(cpue = 1, lf = 0), plus_lf = c(cpue = 0, lf = 1), full = c(cpue = 1, lf = 1))
res <- list()
for (nm in names(variants)) { v <- variants[[nm]]; x <- x0
  x$data$cpue_switch <- if (v[["cpue"]] == 1) x0$data$cpue_switch else 0L; x$data$lf_switch <- if (v[["lf"]] == 1) x0$data$lf_switch else 0L
  tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, silent = TRUE))[[3]]
  tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); nops <- as.numeric(system(paste("wc -l <", tf), intern = TRUE)); unlink(tf)
  par <- obj$par; g <- med(function() obj$gr(par + rnorm(length(par), 0, 1e-6))); f <- med(function() obj$fn(par + rnorm(length(par), 0, 1e-6)))
  res[[nm]] <- c(build_s = tb, tape_lines = nops, fn_ms = 1000 * f, gr_ms = 1000 * g); print(res[[nm]]); flush.console() }
# profile the taping (R side) of the full model
Rprof(file.path(OUT, "05c-build.prof"), interval = 0.01); obj <- RTMB::MakeADFun(func = cmb(opal_model, x0$data), parameters = x0$parameters, map = x0$map, silent = TRUE); Rprof(NULL)
sm <- summaryRprof(file.path(OUT, "05c-build.prof"))
res$prof_self <- head(sm$by.self, 25); res$prof_total <- head(sm$by.total, 25)
print(res$prof_self); print(res$prof_total)
saveRDS(res, file.path(OUT, "05c-components.rds"))
