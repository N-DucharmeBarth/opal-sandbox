suppressMessages(library(opal,lib.loc=c('opal-library',.libPaths())))
res<-list()
for(k in c("now","right")){f<-readRDS(paste0("m1-",k,".rds")); r<-opal_report(f); d<-f$data; p<-f$parameters
cat("==",k,"A1",d$A1,"A2",d$A2,"\n"); g<-get_growth(d$n_age,d$A1,d$A2,exp(p$log_L1),exp(p$log_L2),p$log_k); cat("length",round(head(g,6),2),"\n")
sp<-r$spawning_potential_a; cat("SP",signif(sp[1:10],3),"\n"); N0<-exp(-.135*(0:43)); N0[44]<-N0[44]/(1-exp(-.135)); cat("SPR0",sum(N0*sp),"\n")
b<-f$fit; o<-Filter(function(x) is.list(x)&&!is.null(x$objective),list(f$opt,f$fit,f$fit$opt))[[1]]
cat("R0",r$B0/sum(N0*sp),"sel",round(o$par[names(o$par)=="par_sel"],3),"q",round(o$par[names(o$par)=="log_cpue_q"],3),"\n"); res[[k]]<-r}
cat("recruits ratio",round(range(res$right$number_ysa[1:75,1,1]/res$now$number_ysa[1:75,1,1]),3),"\n")
cat("SB ratio",round(range(res$right$spawning_biomass_y/res$now$spawning_biomass_y),4),"\n")
