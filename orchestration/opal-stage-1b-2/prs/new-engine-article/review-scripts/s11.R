source("hdr.R")
cat("--- readRDS instead of opal_read\n"); x <- tr(readRDS("opaka_fit.rds")); print(class(x)); tr(print(opal_estimates(x)[1, 1:3]))
fo <- opal_read("opaka_fit.rds")
cat("--- go on: change something in a fitted object\n")
tr(opal_update(fo, parameters = list(log_h = log(0.7))))
tr(parameter_values(fo, "steepness", init = 0.7))
c2 <- parameter_values(fo$config, "steepness", init = 0.7)
tr(opal_fit(c2))
c3 <- tr(init_from(c2, fo)); 
f3 <- tm(opal_fit(opal_obj(opal_setup(c3, engine = "event_walk")), newton_steps = 5)); print(f3$fit$diagnostics$optimisation$passes[[1]]$iterations)
f3b <- tm(opal_fit(opal_obj(opal_setup(c2, engine = "event_walk")), newton_steps = 5)); print(f3b$fit$diagnostics$optimisation$passes[[1]]$iterations)
cat("--- bias adjust (setup message recommends it)\n"); tr(opal_bias_adjust(fo))
cat("--- mcmc mistakes\n"); tr(opal_posterior(fo)); tr(opal_mcmc(fo, iter = 100, chains = 1))
m <- opal_read("my_mcmc2.rds"); ck <- tr(opal_check(m)); 
cat("--- continue sampling longer from the read object\n")
m2 <- tm(opal_mcmc(m, chains = 4, cores = 4, num_warmup = 400, num_samples = 500, seed = 2)); print(m2); print(nrow(m2$mcmc_history))
tr(plot_prior_posterior(m2)); tr(opal_diagnose(fo) -> dg); print(names(dg))
cat("--- residuals\n"); tr(opal_osa(fo)); 
cat("--- msy / project\n"); tr(opal_msy(fo)); tr(opal_project(fo, n_years = 5))
