source("h.R"); D<-"recruitment_deviation"; I<-"initial_deviation"; B<-"recruitment_bias_adjustment"; IB<-"initial_bias_adjustment"
cfg<-q(initial_state(base(),initial_f=.05,deviations=TRUE)); fz<-function(x) q(parameter_values(x,D,estimate=FALSE))
T<-function(l,c0,f){cat("==",l,"\n"); r<-cap(init_from(c0,f)); cat("  start minus fit",signif(ob(r$v)-f$fit$opt$objective,4),"\n"); invisible(r$v)}
fe<-fitit(cfg); cat("last dev in fit",tail(fe$fit$parameters$rdev_y,2),"\n"); T("ordinary fit (estimated, b=1) into fixed-at-0 cfg",fz(cfg),fe)
T("own fit",cfg,fe); fo<-fitit(fz(cfg)); T("own fixed fit",fz(cfg),fo)
old<-q(parameter_values(fz(cfg),B,init=1)); f1<-fitit(old); z<-T("fixed zeros b=1",fz(cfg),f1); w<-q(parameter_values(z,B,init=1)); T("  after advice",w,f1)
of<-readRDS("oldfit.rds"); T("no initial rows",q(initial_state(base(),initial_f=.05)),of); n<-q(initial_state(base(),initial_f=.05)); r<-try(q(parameter_values(n,IB,init=1)),silent=TRUE); cat(r)
nb<-fz(cfg); nb$parameters<-subset(nb$parameters,parameter!=B); T("no b rows, same fit b=1",nb,f1); T("no b rows, fit b=0",nb,fo)
cap(init_from(fz(cfg),f1$fit$parameters))->z; cap(init_from(cfg,f1))->z
