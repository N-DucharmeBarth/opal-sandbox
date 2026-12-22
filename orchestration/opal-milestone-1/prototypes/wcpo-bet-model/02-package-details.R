suppressPackageStartupMessages(library(opal))
d <- opal_baseline_data; w <- wcpo_bet_data
cat("baseline catch[265,1,12] =", d$catch_obs_ysf[265,1,12], "; wcpo_bet catch =", w$catch_obs_ysf[265,1,12], "\n")
cat("negatives in wcpo_bet_data:", sum(w$catch_obs_ysf < 0), "\n")
cat("catch fishery 12, steps 260:268:", d$catch_obs_ysf[260:268,1,12], "\n")
cat("catch units:", d$catch_units %||% "NA", "\n")
if (!is.null(d$first_yr)) cat("first_yr", d$first_yr, "\n")
x <- readRDS("/tmp/pkg-fit.rds"); rep <- x$report
pr <- d$priors; str(pr, max.level = 1)
print(rep$lp_prior); for (k in names(pr)) print(c(k, unlist(pr[[k]][c("type","par1","par2")])))
# LF/WF effective sample sizes
if (!is.null(d$lf_n)) print(summary(d$lf_n)); if (!is.null(d$wf_n)) print(summary(d$wf_n))
cat("lf_var_adjust", head(d$lf_var_adjust), " wf_var_adjust", head(d$wf_var_adjust), "\n")
# B0 profile using the fitted object
fit <- x$fit; obj <- opal_rtmb(fit, fresh = TRUE); pb <- obj$env$last.par.best
nm <- names(obj$par)
for (b in c(14, 15, 16, 17, 18, 20, 22, 24)) {
  f2 <- function(q) { z <- pb; z[nm != "log_B0"] <- q; z[nm == "log_B0"] <- b; obj$fn(z) }
  g2 <- function(q) { z <- pb; z[nm != "log_B0"] <- q; z[nm == "log_B0"] <- b; obj$gr(z)[nm != "log_B0"] }
  o <- tryCatch(nlminb(pb[nm != "log_B0"], f2, g2, control = list(iter.max = 500, eval.max = 1000)), error = function(e) NULL)
  if (is.null(o) || !is.finite(o$objective)) { cat("log_B0", b, ": no finite optimum (stock cannot support catch)\n"); next }
  r <- obj$report(); cat(sprintf("log_B0 %4.1f  nll %.3f  cpue %.2f lf %.2f wf %.2f rec %.2f prior %.2f pen %.3g maxH %.3g\n", b, o$objective,
      sum(r$lp_cpue), sum(r$lp_lf), sum(r$lp_wf), sum(r$lp_rec), sum(r$lp_prior), sum(r$lp_penalty), max(r$hrate_ysa)))
}
