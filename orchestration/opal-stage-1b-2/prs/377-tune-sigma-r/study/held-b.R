source("pre377.R"); ns<-asNamespace("opal"); a<-as.numeric(commandArgs(TRUE))
orig<-ns$.opal_sigma_refit; first<-ns$.opal_sigma_first_state; for(k in c(".opal_sigma_refit",".opal_sigma_first_state")) unlockBinding(k,ns)
fixed<-function(on){assign(".opal_sigma_refit",if(on)function(value,state,share,...){held<-state$vectors; r<-orig(value,state,1,...); if(is.null(r$failed)){r$b_change<-0; r$state$vectors<-held}; r}else orig,ns)
 assign(".opal_sigma_first_state",if(on)function(fit,fn,estimated)list(x=ns$.opal_sigma_fix(fit),vectors=ns$.opal_sigma_bias_of(fit)) else first,ns)}
inp<-tune_data(cv=a[1],seed=a[2]); f<-tune_fit(inp)
show<-function(k,x){b<-if(is.list(x))x$data$bias_adj_y; cat(k,if(is.list(x))c(round(tuning(x)$sigma_r,4),"se",round(tuning(x)$approximate_se,3),"refits",tuning(x)$n_refits,"mean b",round(mean(b),3)) else "none","\n")}
fixed(FALSE); r<-say("recalc",opal_tune_sigma_r(f,"ss3",check=FALSE)); show("recalculated",r)
fixed(TRUE)
for(s in c(.3,.6,1)){ i2<-inp; i2$parameters$log_sigma_r[]<-log(s); g<-suppressWarnings(suppressMessages(tryCatch(opal_bias_adjust(tune_fit(i2),check=FALSE),error=function(e)NULL))); if(is.null(g)){cat("no b at",s,"\n");next}
 x<-say(paste("fixed",s),opal_tune_sigma_r(g,"ss3",check=FALSE)); show(paste("b held from sigma_r",s,"mean b",round(mean(g$data$bias_adj_y),3),":"),x)
 # hand-made SS3 objective, b held, minimised over all parameters
 if(is.list(x)){o<-tune_ss3_objective(x); m<-nlminb(o$par+.02,o$fn,o$gr,control=list(iter.max=2000,eval.max=2000)); cat("   minimum by hand",exp(m$par[["log_sigma_r"]]),"grad",max(abs(o$gr(m$par))),"\n")}}
x<-say("b=1",opal_tune_sigma_r(f,"ss3",check=FALSE)); show("b held at the fit's own (1)",x)
