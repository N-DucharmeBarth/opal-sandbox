source("/tmp/w/pre7.R"); w<-commandArgs(TRUE)[1]; i<-opaka_inputs(); x<-q(opal_build(opal_obj(i$data,i$parameters,i$map,random="rdev_y")))
r<-function(l,f) cat(l,"passes",f$validation$fit$passes,"failed on",summary(f)$failed_on,"max gradient",f$validation$fit$metrics$max_gradient,"convergence",f$fit$opt$convergence,"\n")
if(w=="default") r("default opal_fit",q(opal_fit(x))) else {f<-q(opal_fit(x,check=FALSE,newton_steps=0L,control=list(iter.max=20,eval.max=40))); r("advice",q(opal_fit(f,newton_steps=5,control=list(iter.max=1000,eval.max=2000))))}
