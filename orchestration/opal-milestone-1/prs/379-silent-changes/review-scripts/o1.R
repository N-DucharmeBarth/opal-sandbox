source("h.R"); D<-"recruitment_deviation"; I<-"initial_deviation"; B<-"recruitment_bias_adjustment"; IB<-"initial_bias_adjustment"
set.seed(1)
cfg<-q(initial_state(base(),initial_f=.05,deviations=TRUE))
# round trips: fits x configurations
mkf<-function(rb,ib,est=TRUE){x<-cfg; if(est) x<-q(parameter_values(x,I,estimate=TRUE)); x<-q(parameter_values(x,B,init=rb)); x<-q(parameter_values(x,IB,init=ib)); x}
F1<-list(ramp=fitit(mkf(seq(.1,.9,len=15),seq(0,.8,len=24))),one=fitit(mkf(1,1)),zero=fitit(mkf(0,0)))
fz<-function(x) q(parameter_values(q(parameter_values(x,D,estimate=FALSE)),I,estimate=FALSE))
C1<-list(fixed0=fz(cfg),fixedval=q(parameter_values(q(parameter_values(fz(cfg),D,init=.3)),I,init=.2)),halffixed=q(parameter_values(fz(cfg),D,estimate=FALSE,index=1:7)))
for(f in names(F1)) for(k in names(C1)){z<-q(init_from(C1[[k]],F1[[f]])); cat("RT",f,k,signif(ob(z)-F1[[f]]$fit$opt$objective,3),"\n")}
# estimated config: same config round trip
own<-mkf(seq(.1,.9,len=15),seq(0,.8,len=24)); r<-cap(init_from(own,F1$ramp)); cat("OWN",ob(r$v)-F1$ramp$fit$opt$objective,"\n")
# initial_state on a fitted 0-dev model vs no deviations
a<-ob(q(initial_state(base(),initial_f=.05))); b<-ob(cfg); cat("initial_state zeros vs none",signif(b-a,3),"\n")
# a fixed zero that stays zero while the fit had b=1
o<-q(parameter_values(cfg,D,estimate=FALSE)); o$parameters$init[o$parameters$parameter==B]<-1; fo<-fitit(o); cat("== fit had fixed zeros at b=1, cfg b=0\n"); r<-cap(init_from(q(parameter_values(cfg,D,estimate=FALSE)),fo)); s<-cap(opal_setup(r$v)); cat("diff",ob(r$v)-fo$fit$opt$objective,"\n")
