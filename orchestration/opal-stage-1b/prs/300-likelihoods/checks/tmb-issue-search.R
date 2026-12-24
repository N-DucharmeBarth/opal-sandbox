# Look for failures of the inner search that nobody forces. TMB's own function, with a note where it stops.
suppressMessages(library(RTMB))
src <- deparse(TMB::tmbprofile); i <- grep("is.na(ynext)", src, fixed = TRUE); stopifnot(length(i) == 1)
src[i] <- "if (is.na(ynext)) { stopped <<- rbind(stopped, data.frame(k = name, from = that, at = xnext + that, y = ycurrent - yinit))"
g <- eval(parse(text = src)); environment(g) <- asNamespace("TMB"); stopped <- NULL
assignInNamespace("tmbprofile", g, "TMB")
try_model <- function(label, f, par, y, range, discrete = TRUE, ...) {
  stopped <<- NULL
  o <- try({ o <- MakeADFun(f, par, random = "u", map = list(z = factor(NA)), silent = TRUE); o$fn(); o }, silent = TRUE)
  if (inherits(o, "try-error")) return(c(FALSE, FALSE))
  r <- suppressWarnings(try(oneStepPredict(o, "y", method = "oneStepGeneric", discrete = discrete, range = range, trace = FALSE)$residual, silent = TRUE))
  bad <- if (!is.null(stopped)) stopped[stopped$at >= range[1] & stopped$at <= range[2], ]
  bad <- if (!is.null(bad)) bad[is.finite(bad$y) & bad$y < 6, ]
  if (is.numeric(r) && NROW(bad)) cat(label, "| stops inside the range:", NROW(bad), "| residuals finite:", if (is.numeric(r)) sum(is.finite(r)) else "error", "of", length(y), "\n")
  if (is.numeric(r) && NROW(bad)) print(head(bad, 4), row.names = FALSE)
  c(is.numeric(r), NROW(bad) > 0)
}
n <- 8
walk <- function(u, s) -dnorm(u[1], 0, 2, TRUE) - sum(dnorm(diff(u), 0, s, TRUE))
soft <- function(x) log(1 + exp(x))
M <- list(
 nb_walk = list(function(p) { y <- OBS(y); u <- p$u; walk(u, p$z) - sum(dnbinom2(y, exp(u), exp(u) + exp(2 * u) / 2, log = TRUE)) }, "c", TRUE),
 pois_ricker = list(function(p) { y <- OBS(y); u <- p$u; k <- length(u); -dnorm(u[1], 1, 1, TRUE) - sum(dnorm(u[-1], u[-k] + 1.5 * (1 - exp(u[-k]) / 10), p$z, TRUE)) - sum(dpois(y, exp(u), log = TRUE)) }, "c", TRUE),
 pois_soft = list(function(p) { y <- OBS(y); u <- p$u; -sum(dnorm(u, 0, p$z, TRUE)) - sum(dpois(y, soft(3 * u), log = TRUE)) }, "c", TRUE),
 pois_logistic = list(function(p) { y <- OBS(y); u <- p$u; walk(u, p$z) - sum(dpois(y, 40 * plogis(u), log = TRUE)) }, "c", TRUE),
 pois_quad = list(function(p) { y <- OBS(y); u <- p$u; -sum(dnorm(u, 0, p$z, TRUE)) - sum(dpois(y, exp(1 + u - u^2 / 4), log = TRUE)) }, "c", TRUE),
 sv = list(function(p) { y <- OBS(y); u <- p$u; walk(u, p$z) - sum(dnorm(y, 0, exp(u / 2), log = TRUE)) }, "r", FALSE),
 norm_exp = list(function(p) { y <- OBS(y); u <- p$u; -sum(dnorm(u, 0, p$z, TRUE)) - sum(dnorm(y, exp(u), 0.3, log = TRUE)) }, "r", FALSE),
 norm_sq = list(function(p) { y <- OBS(y); u <- p$u; walk(u, p$z) - sum(dnorm(y, u^2 / 4, 0.5, log = TRUE)) }, "r", FALSE),
 norm_ricker = list(function(p) { y <- OBS(y); u <- p$u; k <- length(u); -dnorm(u[1], 1, 1, TRUE) - sum(dnorm(u[-1], u[-k] + 1.5 * (1 - exp(u[-k]) / 10), p$z, TRUE)) - sum(dnorm(y, u, 0.3, log = TRUE)) }, "r", FALSE),
 theta_log = list(function(p) { y <- OBS(y); u <- p$u; k <- length(u); -dnorm(u[1], 1, 1, TRUE) - sum(dnorm(u[-1], u[-k] + 0.8 * (1 - exp(4 * (u[-k] - 2))), p$z, TRUE)) - sum(dnorm(y, u, 0.3, log = TRUE)) }, "r", FALSE),
 t_walk = list(function(p) { y <- OBS(y); u <- p$u; walk(u, p$z) - sum(dt((y - u) / 0.3, 3, log = TRUE)) }, "r", FALSE),
 cauchy_state = list(function(p) { y <- OBS(y); u <- p$u; sum(log(1 + (diff(u) / p$z)^2)) + u[1]^2 / 8 - sum(dnorm(y, u, 0.3, log = TRUE)) }, "r", FALSE))
for (m in names(M)) { tot <- c(0, 0, 0)
  for (z in c(0.3, 1, 2)) for (s in 1:5) { set.seed(s)
    y <- if (M[[m]][[2]] == "c") rpois(n, exp(rnorm(n, 1.5, 0.7))) else rnorm(n, 1, 1)
    a <- try_model(paste(m, "z", z, "seed", s), M[[m]][[1]], list(u = numeric(n) + 0.1, z = z), y, if (M[[m]][[2]] == "c") c(0, Inf) else c(-Inf, Inf), M[[m]][[3]])
    tot <- tot + c(1, a) }
  cat("##", m, "models", tot[1], "with residuals", tot[2], "with an early stop", tot[3], "\n") }
