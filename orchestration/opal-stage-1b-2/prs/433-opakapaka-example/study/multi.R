source(file.path(commandArgs(TRUE)[1],"fits.R")); V<-commandArgs(TRUE)[2]
i<-switch(V,today=make(),fixed=make(growth=TRUE,ramp=TRUE),error=make(growth=TRUE,ramp=TRUE,cpue=c(.2,.15),seed=433),march=make("574fd74f",TRUE,TRUE,se=TRUE),marchold=make("574fd74f",se=TRUE))
cp<-i$data$cpue_data; i$data$cpue_data<-as.data.frame(lapply(as.list(cp),function(v){attributes(v)<-NULL;v})); z<-fit(i,"0.2.0"); r<-z$r; d<-z$f$data
x0<-z$f$fit$opt$par; o<-q(opal_rtmb(z$f)); b<-q(get_bounds(o,i$parameters)); set.seed(11); R<-t(sapply(1:14,function(k){ st<-pmin(pmax(x0+rnorm(length(x0),0,if(k%%2) .1 else .3),b$lower+1e-6),b$upper-1e-6); v<-tryCatch({a<-nlminb(st,o$fn,o$gr,lower=b$lower,upper=b$upper,control=list(eval.max=5000,iter.max=5000)); a<-nlminb(a$par,o$fn,o$gr,lower=b$lower,upper=b$upper,control=list(eval.max=5000,iter.max=5000,rel.tol=1e-12)); c(a$objective,exp(a$par[["log_B0"]]))},error=function(e)c(NA,NA)); v}))
cat(V,"default",round(z$obj,3),round(z$b0,1),"| other starts: ",paste(sort(unique(paste(round(R[,1],2),round(R[,2],0)))),collapse="; "),"| PD",q(check_hessian_ok<-all(eigen(optimHess(x0,o$fn,o$gr),only.values=TRUE)$values>0)),"
")
