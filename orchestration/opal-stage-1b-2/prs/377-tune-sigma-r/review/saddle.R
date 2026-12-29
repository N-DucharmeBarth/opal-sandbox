library(opal); for(h in list.files("head/tests/testthat","^helper",full.names=TRUE)) try(source(h),silent=TRUE); q<-function(e)suppressWarnings(suppressMessages(e))
# own SS3 objective, joint fit with b held at the package's answer
for(sd in c(1,3,4)){ i<-tune_data(cv=.5,seed=sd); f<-q(tune_fit(i)); x<-q(opal_tune_sigma_r(f,"ss3",check=FALSE)); s<-tuning(x)$sigma_r; b<-c(x$data$bias_adj_y,x$data$init_bias_adj_a); n<-length(b)
 map<-x$map; map$log_sigma_r<-NULL; o<-q(RTMB::MakeADFun(opal:::cmb(opal_model,x$data),x$fit$parameters,map=map,silent=TRUE)); k<-which(names(o$par)=="log_sigma_r")
 fn<-function(p)o$fn(p)-(n-sum(b))*p[k]; gr<-function(p){g<-as.vector(o$gr(p));g[k]<-g[k]-(n-sum(b));g}
 ev<-min(eigen(o$he(o$par),only.values=TRUE)$values); out<-sapply(c(-.05,.05),function(d){p<-o$par;p[k]<-p[k]+d;r<-nlminb(p,fn,gr,lower=replace(rep(-Inf,length(p)),k,log(.02)),upper=replace(rep(Inf,length(p)),k,log(5)),control=list(iter.max=2000,eval.max=2000));c(exp(r$par[k]),r$objective-fn(o$par))})
 cat("seed",sd,"answer",s,"package SE",tuning(x)$se_log_sigma_r,"slope",gr(o$par)[k],"min eigen",ev,"| SS3 run started 5% below ends at",out[1,1],"dobj",out[2,1],"; 5% above",out[1,2],"dobj",out[2,2],"\n")}
