.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-combo",.libPaths())); suppressMessages(library(opal)); options(warn=-1)
a<-opal_read(system.file("extdata","opaka_quickstart_fit.rds",package="opal")); B<-function(x) unname(exp(x$fit$parameters$log_B0)); n<-75
f<-function(b) suppressMessages(opal_fit(opal_update(a,data=modifyList(a$data,list(bias_adj_y=rep(b,n)))),newton_steps=5,check=FALSE))
for(b in c(1,0)){ x<-f(b); y<-suppressMessages(opal_bias_adjust(x)); z<-suppressMessages(opal_bias_adjust(x,max_refits=6)); cat("start b",b,"B0",B(x)," 1 refit",B(y)," settled",B(z)," n",z$fit$diagnostics$bias_adjustment$n_refits,"\n")
 if(b==1){ cat("message at fit with b=1:\n"); tryCatch(invisible(opal_fit(opal_update(a,data=modifyList(a$data,list(bias_adj_y=rep(1,n)))))),message=function(m) cat(conditionMessage(m),"\n"))}}
