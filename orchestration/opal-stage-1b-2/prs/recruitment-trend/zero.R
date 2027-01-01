suppressMessages({library(opal, lib.loc="lib"); library(ggplot2)}); q <- function(e) suppressMessages(suppressWarnings(e)); a <- commandArgs(TRUE); g <- as.numeric(a[1])
i <- opaka_quickstart_inputs(); cfg <- q(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1)))
d <- cfg$data$indices; k <- d$index=="index_1"; set.seed(1); e <- rnorm(sum(k),0,.1); d$value[k] <- d$value[k]*(1+g)^pmax(0,d$year[k]-1990)*exp(e); cfg$data$indices <- d
fit <- function(c2) q(opal_fit(opal_obj(opal_setup(c2,engine="event_walk")),newton_steps=3))
f <- fit(cfg)
o <- opal_rtmb(f, fresh=TRUE); p <- f$fit$opt$par; r1 <- o$report(p); nm <- grep("unfished|ssb0|sb0", names(r1), ignore.case=TRUE, value=TRUE); cat("names:", head(names(r1),40), "\n")
c0 <- f$config; k <- c0$parameters$parameter %in% c("recruitment_deviation","initial_deviation"); print(unique(c0$parameters$parameter)); b0 <- opal_estimates(f); b0 <- b0$estimate[b0$label=="B0"]
c0 <- q(init_from(c0, f)); c0$parameters$init[k] <- 0; x0 <- q(opal_obj(opal_setup(c0, engine="event_walk"))); r0 <- opal_report(x0); cat("names", names(r0), "\n")
v <- rowSums(as.matrix(r0$spawning_output_unfished))
v <- as.numeric(v); cat("## zero deviations, unfished/B0: start", round(v[1]/b0,3), "min", round(min(v)/b0,3), "last", round(tail(v,1)/b0,3), "\n"); print(c0$recruitment_bias_adjustment[1:3,]); b <- c0$parameters[c0$parameters$parameter=="recruitment_bias_adjustment",]; cat("## bias adj", paste(round(unique(b$init),2)[1:12],collapse=" "), "\n")
saveRDS(v/b0, paste0("zero",a[1],".rds"))
