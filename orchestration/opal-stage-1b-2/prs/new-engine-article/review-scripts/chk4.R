suppressMessages(library(opal)); load("article.RData")
# the same model without the rows added to `outputs` before the fit
plain <- dome; plain$outputs <- subset(dome$outputs, origin != "user")
t0 <- Sys.time(); f <- suppressMessages(opal_fit(opal_obj(opal_setup(plain, engine = "event_walk")), newton_steps = 5))
out <- f$config$outputs; seen <- out[c(1, 1), ]; seen$quantity <- "vulnerable_biomass"; seen$target <- c("cpue", "survey"); seen$origin <- "user"
f2 <- opal_update(f, outputs = rbind(out, seen)); o <- opal_derived(f2, "outputs")
print(table(o$quantity)); cat("same objective:", all.equal(f2$fit$opt$objective, fit$fit$opt$objective), " secs", round(as.numeric(Sys.time() - t0, units = "secs"), 1), "\n")
a <- subset(o, quantity == "vulnerable_biomass"); b <- subset(opal_derived(fit, "outputs"), quantity == "vulnerable_biomass"); cat("same values:", all.equal(a$value, b$value, tolerance = 1e-6), "\n")
