.libPaths(c("lib-three2",.libPaths())); library(opal); q <- function(e) suppressMessages(suppressWarnings(e))
i <- opaka_quickstart_inputs(); cfg <- q(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1))); sh <- function(c0) {k <- which(c0$parameters$parameter=="catchability"); for (n in c("init","lower","upper","prior_par1","prior_par2")) c0$parameters[[n]][k] <- c0$parameters[[n]][k[1]]; c0$parameters$share[k] <- "one"; c0}
show <- function(x) {k <- x$parameters$parameter=="catchability"; x$parameters[k,c("version","init","lower","upper","share")]}
C <- sh(cfg); U <- q(tryCatch(setting(C,"catchability_unit","uncentred"),error=function(e) {cat(conditionMessage(e),"\n"); NULL})); print(show(C)); if (!is.null(U)) print(show(U))
ft <- function(x) q(opal_fit(opal_obj(opal_setup(x,engine="event_walk")),check=FALSE)); fC <- ft(C); print(opal_estimates(fC)[opal_estimates(fC)$parameter=="catchability",c("label","estimate")])
n <- q(init_from(U,fC)); cat("## centred shared fit -> uncentred shared cfg\n"); print(show(n)); s <- tryCatch({x <- q(opal_obj(opal_setup(n,engine="event_walk"))); paste("accepted; starts", paste(signif(exp(unique(x$parameters$log_cpue_q)),5),collapse=" "))},error=function(e) conditionMessage(e)); cat("##",s,"\n")
fU <- ft(U); m <- q(init_from(C,fU)); cat("## uncentred shared fit -> centred\n"); print(show(m))
