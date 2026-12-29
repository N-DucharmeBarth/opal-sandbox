library(opal); for(h in list.files("head/tests/testthat","^helper",full.names=TRUE)) try(source(h),silent=TRUE); q<-function(e)suppressWarnings(suppressMessages(e))
for(z in list(c(3,2),c(1,2),c(1,4),c(.5,3),c(.2,1))){ i<-tune_data(cv=z[1],seed=z[2]); d<-i$data; d$bias_adj_y[]<-1; d$init_bias_adj_a[]<-1; map<-i$map; map$log_sigma_r<-factor(NA)
 L<-sapply(c(.05,.1,.25,.5,.75,1,1.5,1.87,2.5,3),function(s){p<-i$parameters;p$log_sigma_r[]<-log(s); o<-q(RTMB::MakeADFun(opal:::cmb(opal_model,d),p,map=map,random=c("rdev_y","init_rdev_a"),silent=TRUE)); tryCatch(q(nlminb(o$par+.05,o$fn,o$gr))$objective,error=function(e)NA)})
 cat("cv",z[1],"seed",z[2],"marginal nll - min at s=.05 .1 .25 .5 .75 1 1.5 1.87 2.5 3:",round(L-min(L,na.rm=TRUE),2),"\n")}
