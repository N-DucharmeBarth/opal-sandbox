v<-commandArgs(TRUE)[1]; .libPaths(c(v,.libPaths())); suppressMessages(library(opal,lib.loc=v)); q<-function(e) suppressWarnings(suppressMessages(e))
cat("\n==",basename(v),as.character(packageVersion("opal")),"\n")
w<-character()
for(fam in c("multinomial","Dirichlet","Dirichlet-multinomial")) for(k in c("all on","fleet 2 removed","one length sample size 0","cpue off")) {
 z<-q(opal_example_inputs(fam)); d<-z$data
 if(k=="fleet 2 removed") d$removal_switch_f[2]<-1L
 if(k=="cpue off") d$cpue_switch<-0L
 if(k=="one length sample size 0"){ d$lf_n_fi[[1]][3]<-0; if(!is.null(d$lf_n_int_fi)) d$lf_n_int_fi[[1]][3]<-0L; if(fam!="Dirichlet"){i<-7:9; d$lf_obs_flat[i]<-0; d$lf_obs_ints[i]<-0L}}
 w<-character(); r<-try(withCallingHandlers({x<-opal_build(opal_obj(d,z$parameters,z$map)); set.seed(1); opal_rtmb(x)$simulate()},warning=function(e){w<<-c(w,conditionMessage(e));invokeRestart("muffleWarning")},message=function(e){w<<-c(w,conditionMessage(e));invokeRestart("muffleMessage")}),silent=TRUE)
 if(inherits(r,"try-error")) cat(fam,"|",k,"| ERROR",r) else cat(fam,"|",k,"|",paste(grep("obs",names(r),value=TRUE),collapse=","),"| warnings:",length(w),substr(paste(w,collapse=";"),1,90),"\n")
}
