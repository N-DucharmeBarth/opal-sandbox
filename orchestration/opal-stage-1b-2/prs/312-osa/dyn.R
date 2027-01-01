suppressMessages({library(opal, lib.loc="lib"); library(ggplot2)}); q <- function(e) suppressMessages(suppressWarnings(e)); a <- commandArgs(TRUE); g <- as.numeric(a[1])
i <- opaka_quickstart_inputs(); cfg <- q(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1)))
d <- cfg$data$indices; k <- d$index=="index_1"; set.seed(1); e <- rnorm(sum(k),0,.1); d$value[k] <- d$value[k]*(1+g)^pmax(0,d$year[k]-1990)*exp(e); cfg$data$indices <- d
fit <- function(c2) q(opal_fit(opal_obj(opal_setup(c2,engine="event_walk")),newton_steps=3))
f <- fit(cfg)
o <- q(opal_derived(q(opal_update(f,outputs=f$config$outputs)),"outputs")); print(unique(o$quantity)); w <- function(n) {z <- o[o$quantity==n,]; setNames(z$value,z$year)}
sb <- w("spawning_biomass"); dd <- w("dynamic_depletion"); E <- opal_estimates(f); b0 <- E$estimate[E$label=="B0"]; r <- E[grepl("^recruitment_deviation",E$label),]
saveRDS(data.frame(year=as.numeric(names(sb)),sb=sb,unf=sb/dd[names(sb)],b0=b0),paste0("dyn",a[1],".rds")); x <- sb/dd[names(sb)]/b0; cat("##",a[1],"b0",round(b0),"unfished/B0 at 1949,1970,1990,2000,2010,2023:",round(x[c("1949","1970","1990","2000","2010","2023")],2),"max",round(max(x),2),"last fished",round(tail(sb,1)),"dyn dep",round(tail(dd,1),2),"static",round(tail(sb,1)/b0,2),"\n")
