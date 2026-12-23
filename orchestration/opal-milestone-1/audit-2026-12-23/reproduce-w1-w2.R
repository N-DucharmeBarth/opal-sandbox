.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-combo",.libPaths())); suppressMessages(library(opal)); options(warn=-1); q<-function(x) suppressMessages(suppressWarnings(x))
e<-new.env(); i<-opaka_quickstart_inputs(); cal<-list(first_year=1949,dt=1)
cfg<-q(opal_from_legacy(i$data,cal,i$parameters,i$map)); print(table(cfg$parameters$parameter)[c("initial_f","initial_deviation","initial_bias_adjustment")])
ini<-cfg$parameters[cfg$parameters$parameter%in%c("initial_f"),c("parameter","target","init","estimate")]; print(head(ini))
# W2: verb writes fixed zero deviations with b = 1?
c2<-tryCatch(q(initial_state(cfg,deviations=TRUE)),error=function(e) {cat("ERR",conditionMessage(e),"\n");NULL}); if(!is.null(c2)){p<-c2$parameters; print(unique(p[p$parameter%in%c("initial_deviation","initial_bias_adjustment"),c("parameter","init","estimate","origin")]))}
# W1: fit with initial_f into a config without such rows
fit<-opal_read(system.file("extdata","opaka_quickstart_fit.rds",package="opal")); pf<-fit$fit$parameters; cat("names init in fit:",grep("init|log_init",names(pf),value=TRUE),"\n"); print(pf[grep("init_f|log_init",names(pf))])
c3<-cfg; c3$parameters<-c3$parameters[!c3$parameters$parameter%in%c("initial_deviation","initial_f"),]; msgs<-character(); r<-withCallingHandlers(tryCatch(init_from(c3,fit),error=function(e) e),message=function(m){msgs<<-c(msgs,conditionMessage(m));invokeRestart("muffleMessage")},warning=function(m){msgs<<-c(msgs,conditionMessage(m));invokeRestart("muffleWarning")}); cat("init_from:",class(r)[1],if(inherits(r,"error")) conditionMessage(r),"\nmessages:",msgs,"\n")
