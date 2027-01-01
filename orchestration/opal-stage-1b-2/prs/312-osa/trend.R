suppressMessages({library(opal, lib.loc="lib"); library(ggplot2)}); q <- function(e) suppressMessages(suppressWarnings(e)); a <- commandArgs(TRUE); g <- as.numeric(a[1])
i <- opaka_quickstart_inputs(); cfg <- q(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1)))
d <- cfg$data$indices; k <- d$index=="index_1"; set.seed(1); e <- rnorm(sum(k),0,.1); d$value[k] <- d$value[k]*(1+g)^pmax(0,d$year[k]-1990)*exp(e); cfg$data$indices <- d
fit <- function(c2) q(opal_fit(opal_obj(opal_setup(c2,engine="event_walk")),newton_steps=3))
f <- fit(cfg); c0 <- cfg; r0 <- c0$parameters$parameter %in% c("recruitment_deviation"); c0$parameters$init[r0] <- 0; c0$parameters$estimate[r0] <- FALSE; f0 <- tryCatch(fit(c0), error=function(e) {message(conditionMessage(e)); NULL})
E <- opal_estimates(f); r <- E[grepl("^recruitment_deviation",E$label),]; r$year <- as.numeric(sub(".*\\[(\\d+).*","\\1",r$label))
sb <- function(x,w) {o <- q(opal_derived(q(opal_update(x,outputs=x$config$outputs)),"outputs")); o <- o[o$quantity=="spawning_biomass",]; data.frame(year=o$year,v=o$value,run=w)}
S <- rbind(sb(f,"with deviations"), if (!is.null(f0)) sb(f0,"without deviations"))
sr <- cfg$parameters$init[cfg$parameters$parameter=="sigma_r"][1]; m <- summary(lm(estimate~year,r))$coefficients; ar <- arima(r$estimate,order=c(1,0,0),xreg=r$year-1986); za <- ar$coef[3]/sqrt(ar$var.coef[3,3])
saveRDS(list(r=r,S=S,sr=sr,slope=m[2,1]*10,p=m[2,4],par1=2*pnorm(-abs(za)),ac=acf(r$estimate,plot=FALSE)$acf[2],sd=sd(r$estimate),b0=E$estimate[E$label=="B0"],b00=if(!is.null(f0)) opal_estimates(f0)$estimate[1],ok=if(!is.null(f0)) f0$validation$fit$passes), paste0("trend",a[1],".rds"))
