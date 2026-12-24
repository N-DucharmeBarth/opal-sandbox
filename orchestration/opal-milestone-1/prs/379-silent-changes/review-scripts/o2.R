source("h.R"); cfg<-q(initial_state(base(),initial_f=.05,deviations=TRUE)); D<-"recruitment_deviation"
f<-"oldfit.rds"
if(grepl("9d",Sys.getenv("L"))){x<-fitit(cfg); saveRDS(x,f); cat("dev objective",x$fit$opt$objective," own rebuild",ob(q(init_from(cfg,x)))-x$fit$opt$objective,"\n")} else {x<-readRDS(f); r<-cap(init_from(cfg,x)); s<-cap(opal_setup(r$v)); cat("head: same script, old fit; start minus fit",ob(r$v)-x$fit$opt$objective,"\n"); print(unique(bz(r$v,"initial_bias_adjustment"))); print(unique(x$data$init_bias_adj_a))}
