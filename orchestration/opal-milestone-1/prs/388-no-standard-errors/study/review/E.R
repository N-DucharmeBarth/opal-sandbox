source("/tmp/w/pre.R")
# every combination: near-flat models, unchecked fit; opal_check vs shown
g<-q(opal_fit(no_se_obj(c("log_cpue_q","log_cpue_omega")),check=FALSE,newton_steps=5L)); s<-no_se_sdreport(g); par<-g$fit$opt$par; o<-opal_rtmb(g)
cat("exact he min eig",min(eigen(o$he(par))$values)," chol ok:",!inherits(try(chol(o$he(par)),TRUE),"try-error"),"\n"); H2<-optimHess(par,o$fn,o$gr); cat("optimHess min eig",min(eigen(H2)$values),"pdHess",s$pdHess,"\n")
e<-say("unchecked",opal_estimates(g)); print(e[,c("engine_name","estimate","se")]); k<-q(opal_check(g)); e<-say("checked",opal_estimates(k)); say("checked, given sdreport",opal_estimates(k,sdreport=s)); say("unchecked, given sdreport",opal_estimates(g,sdreport=s))
cat("proposed: sdreport(hessian.fixed = exact)\n"); s2<-q(RTMB::sdreport(o,par.fixed=par,hessian.fixed=.opal_fit_hessian(o,par))); cat("pdHess",s2$pdHess,"\n")
for(sd in c(1e-4,1e-3,-1e-3,1e-2)){f<-no_se_at(no_se_obj(c("log_cpue_q","log_cpue_omega")),par+c(0,0,sd));k<-q(opal_check(f))$validation$fit$metrics;cat("shift",sd,"check PD",k$positive_hessian,"min eig",min(eigen(opal_rtmb(f)$he(f$fit$opt$par))$values),"finite shown unchecked",sum(is.finite(q(opal_estimates(f))$se)),"\n")}
z<-no_se_good(); o<-opal_rtmb(z);p<-z$fit$opt$par; a<-q(RTMB::sdreport(o,par.fixed=p));b<-q(RTMB::sdreport(o,par.fixed=p,hessian.fixed=o$he(p))); cat("good fit SE ratio exact/numeric",range(sqrt(diag(a$cov.fixed)/diag(b$cov.fixed))),"\n")
