source("h.R"); s<-readRDS("base.rds"); f<-s$f; D<-"recruitment_deviation"; S<-"selectivity"
cfg<-q(initial_state(base(),initial_f=.05)); r<-list()
r$start<-cfg; r$est<-q(parameter_values(cfg,D,estimate=TRUE)); r$freeze_part_val<-q(parameter_values(cfg,D,init=.2,estimate=FALSE,index=3:5))
r$ramp<-q(parameter_values(cfg,"recruitment_bias_adjustment",init=.5)); r$ramp_est<-q(parameter_values(r$ramp,D,init=.1))
r$initval<-q(initial_state(cfg,initial_f=.05,deviations=rep(.1,24))); r$peryear<-q(recruitment(q(initial_state(base(dt=.25),initial_f=.05)),deviations="per_year"))
r$phase<-q(parameter_values(cfg,D,phase=3)); r$bounds<-q(parameter_values(cfg,"B0",lower=1)); r$userprior<-q(parameter_values(q(priors(cfg,"steepness",prior="normal",par1=.8,par2=.1)),"steepness",init=.7))
r$from_fit<-q(init_from(s$cfg,f)); r$from_list<-q(init_from(s$cfg,f$fit$parameters)); r$legacy_like<-{x<-cfg;x$parameters<-subset(x$parameters,parameter!="recruitment_bias_adjustment");x}
r$DIFF_fixed0<-q(parameter_values(cfg,D,estimate=FALSE)); r$DIFF_prior<-q(parameter_values(cfg,S,slot="l50",init=60)); r$DIFF_fixed_from<-q(init_from(q(parameter_values(s$cfg,D,estimate=FALSE)),f))
for(n in names(r)) cat(n,format(ob(r[[n]]),digits=12),"\n")
