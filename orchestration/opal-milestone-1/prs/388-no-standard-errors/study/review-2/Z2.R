source("/tmp/w/pre6.R"); cfg<-q(spec348_config()); f<-no_se_fit_cfg(cfg); cat("configured fit\n"); say("ok",opal_estimates(f))
# passes opal_check() but blanked, and the reverse; advice on a stopped configured fit
s<-q(opal_fit(q(opal_build(opal_obj(q(opal_setup(cfg))))),check=TRUE,newton_steps=0L,control=list(iter.max=8,eval.max=20))); say("stopped at 8",opal_estimates(s)); g<-q(opal_fit(s,newton_steps=5)); say("advice as printed",opal_estimates(g)); cat("check",g$validation$fit$passes,summary(g)$failed_on,"\n"); g<-q(opal_fit(s,newton_steps=5,control=list(iter.max=1000,eval.max=2000))); say("with a new limit",opal_estimates(g)); cat("check",g$validation$fit$passes,"\n")
u<-no_se_obj("log_cpue_q"); g0<-no_se_good(); p<-unname(g0$fit$opt$par); for(d in c(3,4,6)){k<-q(opal_check(no_se_at(u,p+c(d,0)))); cat("B0 +",d,"opal_check passes",k$validation$fit$passes,"maxg",k$validation$fit$metrics$max_gradient,"\n"); say("est",opal_estimates(k))}
# at bound + ignored + random; errored
r<-no_se_random(); z<-no_se_park(r,1L)$fit; say("random, held, ignored",opal_estimates(z,sdreport=no_se_ignored(z))); say("ignored ok",opal_estimates(r,sdreport=no_se_ignored(r)))
b<-no_se_bounded(); say("bounded no short",opal_estimates(b))
