.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-combo",.libPaths())); suppressMessages(library(opal)); options(warn=-1); q<-function(x) suppressMessages(suppressWarnings(x))
i<-opaka_quickstart_inputs(); cfg<-q(opal_from_legacy(i$data,list(first_year=1949,dt=1),i$parameters,i$map))
# L2 on a configuration with default priors
c1<-q(opal_config(io_yft_obs,dt=.25,length_bins=c(start=10,width=5,count=38))); p<-c1$parameters; cat("prior cols",grep("prior|par",names(p),value=TRUE),"\n"); k<-which(p$parameter=="catchability")[1]; print(p[k,c("parameter","version","init","prior","prior_par1","prior_par2")])
m<-character(); c2<-withCallingHandlers(parameter_values(c1,"catchability",version=p$version[k],init=3),message=function(x){m<<-c(m,conditionMessage(x));invokeRestart("muffleMessage")}); print(c2$parameters[which(c2$parameters$parameter=="catchability")[1],c("init","prior","prior_par1","prior_par2")]); cat("messages:",m,"\n")
# L3
E<-new.env(); for(n in c("opal_baseline_data","opal_baseline_parameters")) data(list=n,package="opal",envir=E)
f<-function(p,lab){m<-character(); o<-withCallingHandlers(tryCatch(opal_obj(E$opal_baseline_data,p,model="baseline"),error=function(e) e),message=function(x){m<<-c(m,conditionMessage(x));invokeRestart("muffleMessage")},warning=function(x){m<<-c(m,conditionMessage(x));invokeRestart("muffleWarning")})
 if(inherits(o,"error")) return(cat(lab,"ERR",conditionMessage(o),"\n")); o<-q(opal_build(o)); n<-names(opal_rtmb(o)$par); cat(lab,"estimated",length(n)," par_sel",sum(n=="par_sel")," messages:",length(m),substr(m,1,150),"\n")}
p<-E$opal_baseline_parameters; f(p,"bundled"); p2<-p; p2$log_k_mult<-0; E$opal_baseline_data$k_mult_ages<-5L; f(p2,"K multiplier")
