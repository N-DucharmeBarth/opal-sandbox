# Diagnose opal's bundled WCPO bigeye (opal_baseline_*) on the installed opal.
suppressPackageStartupMessages(library(opal))
cat("opal", as.character(packageVersion("opal")), "\n")
d <- opal_baseline_data; p <- opal_baseline_parameters; m <- opal_baseline_map
cat("n_year", d$n_year, "n_season", d$n_season, "n_fishery", d$n_fishery, "n_age", d$n_age, "\n")
cat("lf fisheries:", sort(unique(d$lf_fishery %||% NA)), " n_lf", d$n_lf, "\n")
cat("wf fisheries:", sort(unique(d$wf_fishery %||% NA)), " n_wf", d$n_wf, "\n")
co <- d$catch_obs_ysf
cat("catch_obs dims", dim(co), " NA:", sum(is.na(co)), " neg:", sum(co < 0, na.rm=TRUE), " zero:", sum(co == 0, na.rm=TRUE), "\n")
cat("estimated pars:", paste(setdiff(names(p), names(m)), collapse=" "), "\n")
cat("mapped (fixed) pars:", paste(names(m), collapse=" "), "\n")
cat("start log_B0", p$log_B0, "\n")
fit <- opal_obj(data = d, parameters = p, map = m)
fit <- suppressWarnings(opal_fit(fit, newton_steps = 5L))
o <- fit$fit$opt
cat("objective", format(o$objective, digits = 12), "\n")
print(fit$bounds$lower[grep("B0", names(fit$bounds$lower))]); print(fit$bounds$upper[grep("B0", names(fit$bounds$upper))])
cat("log_B0 est", o$par[names(o$par) == "log_B0"], "\n")
obj <- opal_rtmb(fit, fresh = TRUE); pb <- obj$env$last.par.best
g <- obj$gr(pb); names(g) <- names(obj$par); cat("grad log_B0", g[names(g)=="log_B0"], " max|gr| other", max(abs(g[names(g)!="log_B0"])), "\n")
rep <- obj$report(pb)
cp <- rep$catch_pred_ysf
cat("pred dims", dim(cp), " pred nonfinite:", sum(!is.finite(cp)), " pred neg:", sum(cp < 0, na.rm=TRUE), "\n")
dg <- opal:::.opal_diagnose_report(d, obj$env$parList(par = pb), rep)
print(dg$checks[!dg$checks]); str(dg$metrics)
if (identical(dim(cp), dim(co))) {
  bad <- which(!is.finite(cp) | cp < 0 | !is.finite(co) | co < 0, arr.ind = TRUE)
  print(head(bad, 20))
  err <- abs(cp - co) / pmax(1, co)
  w <- which(err == max(err, na.rm=TRUE), arr.ind=TRUE); cat("max finite rel err", max(err, na.rm=TRUE), "at"); print(w)
}
cat("max hrate", max(rep$hrate_ysa), " lp_penalty", rep$lp_penalty, " init pen", rep$lp_init_penalty, "\n")
hy <- apply(rep$hrate_ysa, 1, max); cat("years with max hrate > 0.9:", which(hy > 0.9), "\n")
cat("B0", rep$B0, " final depletion", tail(rep$spawning_biomass_y,1)/rep$B0, "\n")
nll <- c(prior=sum(rep$lp_prior), pen=sum(rep$lp_penalty), rec=sum(rep$lp_rec), cpue=sum(rep$lp_cpue), lf=sum(rep$lp_lf), wf=sum(rep$lp_wf)); print(nll)
saveRDS(list(fit = fit, report = rep, diag = dg), "/tmp/pkg-fit.rds")
