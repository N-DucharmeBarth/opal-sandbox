# M2 (#300): index residuals of the new engine against integration, 500 random cases with outliers to 60 SDs.
# Needs opal at tmp-300-joined in /home/user/opal-300; the helpers are those of its test-engine-predict.R.
S<-"/tmp/claude-0/s/841962439794/scratchpad/"; options(width=200)
suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE)); library(testthat); source(paste0(S,"ph.R")); 
q0<-deparse(TMB::tmbprofile); nf<-0L
j0<-grep("y <- try(f.original(x)",q0,fixed=TRUE); q0[j0]<-paste(".GlobalEnv$nf <- .GlobalEnv$nf + 1L;",q0[j0])
tp<-eval(parse(text=q0)); environment(tp)<-asNamespace("TMB"); 
g<-RTMB:::oneStepPredict_patch; ge<-new.env(parent=environment(g)); ge$tmbprofile<-tp; environment(g)<-ge; assignInNamespace("oneStepPredict_patch",g,"RTMB")
invisible(.opal_walks_readable())
one<-function(m,k,...){ q<-.opal_predict(m,"index_obs",k,seq_len(k-1L),discrete=FALSE,seed=NULL,...); z<-.opal_tail_residual(as.matrix(q[1:3]),.5); if(q$reason!=""||q$short) z<-NaN; z}
fixed<-function(m,k,sd,div,first=c(10,30,45,70,100,150,225,340,500,650)){ last<-NaN; for(y in first){ z<-one(m,k,ytol=y,h=sd/div,adaptive=FALSE,maxit=20000); if((y==10&&is.finite(z)&&abs(z)<=2)||isTRUE(abs(z-last)<1e-3)) return(z); last<-z}; NaN}
adapt<-function(m,k,st,first=c(10,30,45,70,100,150,225,340,500,650)){ last<-NaN; for(y in first){ z<-one(m,k,ytol=y,ystep=st,maxit=20000+0*y); if((y==10&&is.finite(z)&&abs(z)<=2)||isTRUE(abs(z-last)<1e-3)) return(z); last<-z}; NaN}
integ<-function(m,k,sd){ z<-one(m,k); z}
exact<-function(Y,cv,su,sd){u<-seq(-45,45,length.out=200001)*su; w<-dnorm(u,0,su,log=TRUE); L<-function(v) max(v)+log(sum(exp(v-max(v)))); gg<-(Y-cv(u))/sd; lo<-L(w+pnorm(gg,log.p=TRUE))-L(w); up<-L(w+pnorm(gg,lower.tail=FALSE,log.p=TRUE))-L(w); if(lo<up) qnorm(lo,log.p=TRUE) else -qnorm(up,log.p=TRUE)}
M<-list(now=function(m,k,sd) .opal_predict_index(m,k,seq_len(k-1L),sd)$residual, a.3=function(m,k,sd) adapt(m,k,.3), a.1=function(m,k,sd) adapt(m,k,.1), a.05=function(m,k,sd) adapt(m,k,.05),
 f2=function(m,k,sd) fixed(m,k,sd,2), f3=function(m,k,sd) fixed(m,k,sd,3), f4=function(m,k,sd) fixed(m,k,sd,4), f8=function(m,k,sd) fixed(m,k,sd,8))
bench<-function(cases,meth=names(M)){ R<-NULL; for(i in seq_along(cases)){ c<-cases[[i]]; ex<-exact(c$y,c$cv,c$su,c$sd); r<-c(ex=ex); for(v in meth){ m<-index_model(c$y,c$sd,c$su,1,c$cv); 
  if(v!="now") m$env$obs$index_obs<-m$env$obs$index_obs+100; nf<<-0L; z<-suppressWarnings(M[[v]](m,1L,c$sd)); r<-c(r,setNames(c(z,nf),paste0(c("z","n"),v)))}; R<-rbind(R,data.frame(t(r),sd=c$sd,su=c$su,lab=c$lab))}
 cat("cases",nrow(R),"\n"); for(v in meth){e<-abs(R[[paste0("z",v)]]-R$ex); n<-R[[paste0("n",v)]]; cat(sprintf("%-5s max %.3f  >.01 %3d  >.1 %3d  >.5 %3d  blank %3d  evals mean %.0f max %d total %d\n",v,max(e,na.rm=TRUE),sum(e>.01,na.rm=TRUE),sum(e>.1,na.rm=TRUE),sum(e>.5,na.rm=TRUE),sum(is.na(e)),mean(n),max(n),sum(n)))}; invisible(R)}
for(i in 1:500){ n<-names(cvs)[i%%6+1]; cv<-cvs[[n]]; sd<-exp(runif(1,log(.02),log(1))); su<-runif(1,.05,1.2); y<-cv(rnorm(1)*su)+sd*(if(i%%2) rnorm(1) else sample(c(-1,1),1)*exp(runif(1,log(3),log(60)))); C[[i]]<-list(y=y,cv=cv,su=su,sd=sd,lab=n)}
R<-bench(C,"now"); R$e<-abs(R$znow-R$ex); print(R[order(-R$e),][1:12,],digits=4); cat("blank with exact below 30:\n"); print(R[is.na(R$znow)&abs(R$ex)<30,],digits=4)
