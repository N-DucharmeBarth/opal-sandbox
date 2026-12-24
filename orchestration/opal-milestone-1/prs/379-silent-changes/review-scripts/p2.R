source("h.R"); s<-readRDS("base.rds"); f<-s$f; O<-f$fit$opt$objective; D<-"recruitment_deviation"; ref<-s$cfg; m<-q(weights(ref,"length_composition",distribution="multinomial"))
rt<-function(lab,cfg,ft){cat("==",lab,"\n"); r<-cap(init_from(cfg,ft)); w<-runp(r); r2<-cap(init_from(w,ft)); cat("  diff",ob(r2$v)-ft$fit$opt$objective,"\n"); invisible(r)}
f1<-fitit(q(parameter_values(ref,"length_comp_theta",target="PS",init=1,estimate=FALSE))); rt("B3 one fixed",m,f1)
f2<-fitit(q(parameter_values(ref,"length_comp_theta",init=1,estimate=FALSE))); rt("B3 both fixed",m,f2)
fd<-fitit(q(weights(ref,"length_composition",distribution="dirichlet"))); rt("dirichlet",m,fd)
fm<-fitit(m); rt("multinomial fit",m,fm); rt("multinomial fit, DM cfg",ref,fm)
cat("== S1 list\n"); v<-fm$fit$parameters; v$log_lf_tau[]<-1.5; cap(init_from(m,v))->z; v$log_init_F_f[]<-log(.3); z<-cap(init_from(q({x<-m;x$parameters<-subset(x$parameters,parameter!="initial_f");x}),v)); w<-runp(z); cap(init_from(w,v))->z
cat("== S2\n"); n<-q(initial_state(base(),initial_f=c(LL=.05))); n<-q(parameter_values(n,"initial_f",target="LL",lower=.001,upper=1,phase=2)); z<-cap(init_from(n,f)); w<-runp(z); print(P(w,"initial_f")); rt("S2 plain rows",q(initial_state(base(),initial_f=c(LL=.05))),f); rt("nothing",base(),f)
cat("== S3 lists\n"); c1<-q(parameter_values(q(parameter_values(ref,D,estimate=FALSE)),"initial_deviation",estimate=FALSE)); z<-cap(init_from(c1,f$fit$parameters))$v; cat(" diff",ob(z)-O,"\n"); a<-q(parameter_values(ref,D,init=.3,estimate=FALSE)); a<-q(parameter_values(a,"recruitment_bias_adjustment",init=0)); x<-q(opal_build(opal_obj(q(opal_setup(a))))); z<-cap(init_from(a,x$parameters))$v; cat(" own list diff",ob(z)-x$build$objective,"\n")
