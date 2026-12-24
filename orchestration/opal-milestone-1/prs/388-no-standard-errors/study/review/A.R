source("/tmp/w/pre.R")
g<-no_se_good(); say("good computed",opal_estimates(g)); say("good given",opal_estimates(g,sdreport=no_se_sdreport(g))); say("good FALSE",opal_estimates(g,sdreport=FALSE))
b<-no_se_bounded(); say("bound computed unchecked",opal_estimates(b)); say("bound FALSE",opal_estimates(b,sdreport=FALSE))
bc<-q(opal_check(b)); cat("status",bc$validation$fit$metrics$status,bc$validation$fit$passes,"\n"); say("bound checked given",opal_estimates(bc,sdreport=no_se_sdreport(b))); say("bound checked FALSE",opal_estimates(bc,sdreport=FALSE))
# near, not at
near<-function(gap){x<-g;bd<-x$bounds;bd$upper[["log_cpue_q"]]<-x$fit$opt$par[["log_cpue_q"]]+gap;y<-q(opal_update(x,parameters=x$fit$parameters,bounds=bd));q(opal_attach_fit(y,x$fit$opt,check=FALSE))}
for(gap in c(1e-3,1e-9)) say(paste("near",gap,"gradient",signif(opal_rtmb(near(gap))$gr(g$fit$opt$par)[2],2)),opal_estimates(near(gap)))
gr<-near(1e-9); chk<-q(opal_check(gr)); cat("check says at_bounds:",chk$validation$fit$metrics$at_bounds$parameter,"active none; PD",chk$validation$fit$metrics$positive_hessian,"\n"); say("near 1e-9 checked",opal_estimates(chk))
# stored check says not PD, sdreport fails
i<-no_se_indefinite(TRUE); real<-get(".opal_estimates_sdreport",ns); unlockBinding(".opal_estimates_sdreport",ns); assign(".opal_estimates_sdreport",function(fit) stop("boom"),ns)
say("checked not PD + failing sdreport",opal_estimates(i)); say("bound checked + failing",opal_estimates(bc)); say("bound unchecked + failing",opal_estimates(b)); assign(".opal_estimates_sdreport",real,ns)
bad<-no_se_sdreport(g); bad$pdHess<-NULL; say("given sdreport without pdHess",opal_estimates(g,sdreport=bad))
# stale check
st<-i; st$validation$fit$payload_id<-"x"; say("stale check",opal_estimates(st))
# random
x<-q(opal_build(small_opal_object(random=TRUE))); r<-q(opal_fit(x,check=FALSE)); say("random good",opal_estimates(r)); say("random given",opal_estimates(r,sdreport=no_se_sdreport(r)))
o<-r$fit$opt; gg<-as.vector(opal_rtmb(r)$gr(o$par)); bd<-r$bounds; if(gg[1]<0) bd$upper[1]<-o$par[1] else bd$lower[1]<-o$par[1]; y<-q(opal_attach_fit(q(opal_update(r,parameters=r$fit$parameters,bounds=bd)),o,check=FALSE)); say(paste("random, fixed at bound, g",signif(gg,2)),opal_estimates(y))
# only random effects
d<-small_opal_object(random=TRUE); m<-d$map; m$log_B0<-factor(NA); z<-tryCatch(q(opal_fit(opal_build(opal_obj(d$data,d$parameters,m,random="rdev_y")),check=FALSE)),error=function(e)e); if(inherits(z,"error")) cat("only random: fit error",conditionMessage(z),"\n") else say("only random",opal_estimates(z))
# stored files
for(f in c("opaka_quickstart_fit.rds","assessment_example.rds")){z<-q(opal_read(system.file("extdata",f,package="opal")));if(!is.null(z$fit)) say(f,opal_estimates(z))}
# cost
n<-c(fit=0,chk=0);u<-function(nm,k){f<-get(nm,ns);unlockBinding(nm,ns);assign(nm,function(...){n[[k]]<<-n[[k]]+1;f(...)},ns)};u(".opal_fit_hessian","fit");u(".opal_hessian_pd","chk")
q(opal_estimates(g));cat("good unchecked: hessians",n,"\n");n[]<-0;q(opal_estimates(b));cat("bound: ",n,"\n");n[]<-0;q(opal_estimates(r));cat("random good:",n,"\n");n[]<-0;q(opal_estimates(no_se_indefinite()));cat("indef unchecked",n,"\n");n[]<-0;q(opal_estimates(i));cat("indef checked",n,"\n")
