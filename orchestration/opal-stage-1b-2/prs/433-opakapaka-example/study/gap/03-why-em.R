# SS3's calculation in opal (fine bins, mid-year sizes, selected fish, index at 0.5, 2 pulses), then em's assumptions one at a time.
a <- commandArgs(TRUE); txt <- readLines(file.path(a[1], "gap/02-refit.R")); eval(parse(text = txt[seq_len(grep("^V <- list", txt) - 1)]))
J <- switch_inputs(I, pulses = 2, sizes = "middle", index = .5, within = "selected"); p <- readRDS(file.path(a[1], "gap/best-fine.rds"))[["2 pulses, mid sizes, index mid, selected"]]$parameters
ramp <- function(y) .9981 * pmin(pmax((y - 1942.72) / (1948.32 - 1942.72), 0), 1); K <- J
cat("bias columns:", grep("bias", c(names(J$initial_ages), names(J$settlement)), value = TRUE), "\n")
K$initial_ages$bias_adjustment <- ramp(1949 - (J$initial_ages$age_class - 1)); K$settlement$bias_adjustment[] <- ramp(1949 + seq_len(nrow(J$settlement)))
free <- which(!is.na(x$map$par_sel)); multi <- function(inputs, sd, start = p) { best <- NULL; for (s in 0:3) { set.seed(s); q <- start; q$log_cpue_tau[] <- log(sd); if (s > 0) { q$par_sel[free] <- q$par_sel[free] + rnorm(length(free), 0, .3); q$log_B0 <- q$log_B0 + rnorm(1, 0, .15) }
  f <- tryCatch(suppressWarnings(fit_inputs(x, inputs, q)), error = function(e) NULL); if (!is.null(f) && f$gradient < .05 && (is.null(best) || f$objective < best$objective - 1e-6)) best <- f }; best }
show <- function(n, f) { say(n, f); f }
f1 <- show("SS3's calculation, index SD 0.1", multi(J, .1)); f2 <- show("  index SD 0.02", multi(J, .02, f1$parameters)); f3 <- show("  index SD 0.005", multi(J, .005, f2$parameters))
g1 <- show("  em's bias adjustment", multi(K, .1)); g2 <- show("  both: SD 0.02", multi(K, .02, g1$parameters)); g3 <- show("  both: SD 0.005", multi(K, .005, g2$parameters))
# How flat: B0 held at em's 4786 and around, everything else refitted.
m <- x$map; m$log_B0 <- factor(NA); for (B in c(4100, 4400, 4786, 5200)) { q <- f1$parameters; q$log_B0 <- log(B); h <- suppressWarnings(fit_inputs(x, J, q, m)); say(sprintf("  B0 held at %d (objective above the best: %.2f)", B, h$objective - f1$objective), h) }
