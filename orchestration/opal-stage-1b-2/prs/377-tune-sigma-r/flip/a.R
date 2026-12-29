suppressMessages(library(opal,lib.loc="/opt/lib377")); q<-function(e)suppressWarnings(suppressMessages(e)); ns<-asNamespace("opal")
b<-opal_baseline_bounds
base<-q(opal_fit(opal_obj(opal_baseline_data,opal_baseline_parameters,opal_baseline_map,bounds=b[c("lower","upper")]),newton_steps=3L,check=FALSE)); saveRDS(base,"base.rds"); cat("base done\n")
est<-ns$.opal_bias_check_fit(base,"x"); args<-ns$.opal_bias_refit_args(base,"x"); args$check<-FALSE
s0<-ns$.opal_sigma_first_state(base,"x",est); x<-q(do.call(ns$.opal_bias_refit,c(list(ns$.opal_sigma_start(s0$x,s0$vectors,0.78675),s0$vectors),args)))
v<-ns$.opal_bias_vectors(ns$.opal_bias_compute(x,"x",est),x,"values",est)
saveRDS(list(x=x,v=v,args=args,est=est),"s.rds"); cat("start done\n")
