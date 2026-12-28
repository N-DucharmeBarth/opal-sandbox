# M2 (#300): small opal models (index-steps.R part 2), sigma_R 0.6 and 1: blanks, and against the Laplace density on a finer grid.
Sys.setenv(OPAL_024="/tmp/claude-0/s/841962439794/scratchpad/opal024")
f<-readLines("/home/user/s1b/orchestration/opal-stage-1b/prs/300-likelihoods/checks/index-steps.R"); f<-f[seq_len(grep('^for \\(part in strsplit',f)-1)]; eval(parse(text=f)); suppressMessages(library(testthat))
for(h in list.files("/tmp/claude-0/s/841962439794/scratchpad/opal024/tests/testthat","^helper",full.names=TRUE)) if(!exists("make_opal_fit_data")) try(source(h),silent=TRUE)
E<-new.env(parent=asNamespace("opal")); for(n in c("engine-likelihood.R","engine-predict.R")) sys.source(paste0("/home/user/opal-300/R/",n),E)
P<-E$.opal_predict; n<-0L; E$.opal_predict<-function(object,name,subset,...){ q<-P(object,if(name=="index_obs") "cpue_log_obs" else name,subset,...); q}
invisible(E$.opal_walks_readable()); A<-commandArgs(TRUE); T0<-Sys.time(); R<-NULL
for(sigma in c(1,.6)) for(sd in c(.05,.1,.3)) for(ages in list(1L,1:5)) for(seed in 1:4){ m<-opal_index(sigma,sd,ages,seed); o<-m$object; quiet(o$fn()); y<-o$env$obs$cpue_log_obs
 S<-opal:::.opal_osa_scale; S$index_shift<-100; o$env$obs$cpue_log_obs<-y+100; r<-quiet(E$.opal_predict_index(o,1:12,integer(),rep(sd,12)))
 l<-sapply(1:12,function(k) fine(o,k,sd/16)[["z"]]); S$index_shift<-0
 cat("sigma_R",sigma,"sd",sd,"ages",range(ages),"seed",seed,"| blank",sum(r$reason!=""),"| max |now-Laplace|",round(max(abs(r$residual-l),na.rm=TRUE),3),"|",format(round(Sys.time()-T0)),"\n"); R<-rbind(R,data.frame(sigma,sd,ages=length(ages),seed,k=1:12,now=r$residual,reason=r$reason,laplace=l)) ; saveRDS(R,"/tmp/claude-0/s/841962439794/scratchpad/rec.rds")}
R$e<-abs(R$now-R$laplace); print(aggregate(cbind(blank=reason!="",ordinary=reason!=""&abs(laplace)<2,over.02=!is.na(e)&e>.02,over.1=!is.na(e)&e>.1)~sigma+sd+ages,R,sum)); print(table(R$reason)); print(R[order(-R$e),][1:15,],digits=3); print(R[R$reason!="",],digits=3)
