a<-commandArgs(TRUE); suppressMessages(library(opal,lib.loc=c('opal-library',.libPaths())))
i<-opaka_quickstart_inputs(); d<-i$data
if(a[1]=="right"){d$A1<-1; d$A2<-d$n_age}
o<-opal_build(opal_obj(d,i$parameters,i$map)); f<-opal_fit(o)
saveRDS(f,paste0("m1-",a[1],".rds")); r<-opal_report(f)
cat(a[1],"\n"); g<-grep("^mu_a$|spawn|^number_ysa$|B0|deplet|^M$|lp_",names(r),value=TRUE); print(g)
cat("mu_a",round(head(r$mu_a,5),2),"\n"); op<-f$fit$opt; if(is.null(op)) op<-f$opt; print(op$objective); print(op$convergence)
p<-f$obj$env$last.par.best; if(is.null(p)) p<-op$par; print(round(exp(op$par[names(op$par)=="log_B0"]),1))
s<-r$spawning_biomass_y; if(!is.null(s)) print(round(c(first=s[1],last=tail(s,1),dep=tail(s,1)/exp(op$par[["log_B0"]])),3))
ck<-try(opal_check(f)); print(ck)
