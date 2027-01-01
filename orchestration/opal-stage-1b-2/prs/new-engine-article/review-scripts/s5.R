library(opal)
tr <- function(expr) { r <- tryCatch(withCallingHandlers(expr, warning = function(w) {cat("WARNING:", substr(conditionMessage(w),1,500), "\n"); invokeRestart("muffleWarning")}, message = function(m) {cat("MSG:", substr(conditionMessage(m),1,400), "\n"); invokeRestart("muffleMessage")}), error = function(e) {cat("ERROR [", class(e)[1], "]:", substr(conditionMessage(e),1,700), "\n"); NULL}); invisible(r) }
tm <- function(expr) { t0 <- Sys.time(); r <- tr(expr); cat("secs", round(as.numeric(Sys.time()-t0, units="secs"),1), "\n"); r }
sh <- function(f) { e <- opal_estimates(f); print(subset(e, quantity != "recruitment_deviation", c(label, unit, estimate, se, at_bound)), row.names = FALSE) }
cfg <- readRDS("mycfg.rds")
cat("--- double normal trawl\n"); c5 <- tr(form(cfg, "selectivity_length", "trawl", "double_normal"))
print(subset(c5$parameters, quantity == "selectivity_length" & version == "trawl", c(parameter, index, init, lower, upper, estimate, prior)))
print(summary(c5)) -> z
f5 <- tm(opal_fit(opal_obj(suppressMessages(opal_setup(c5, engine = "event_walk"))), newton_steps = 5L)); print(f5); tr(sh(f5))
cat("--- Opakapaka on the new engine\n")
inp <- opaka_quickstart_inputs(); cfgo <- opal_from_legacy(inp$data, list(first_year = 1949, dt = 1), inp$parameters, inp$map)
fo <- tm(opal_fit(opal_obj(opal_setup(cfgo, engine = "event_walk")))); print(fo)
fo5 <- tm(opal_fit(opal_obj(opal_setup(cfgo, engine = "event_walk")), newton_steps = 5L)); print(fo5); tr(sh(fo5))
opal_save(fo5, "opaka_fit.rds")
rep <- opal_report(fo5); cat("report names:\n"); print(names(rep)); str(rep[1:6], max.level = 1)
cat("--- plots?\n"); tr(plot_biomass_spawning(fo5)); tr(plot(fo5)); tr(plot_cpue(fo5))
cat("--- data weights\n"); tr(print(opal_data_weights(fo5)))
cat("--- catchability\n"); tr(print(opal_catchability(fo5)))
