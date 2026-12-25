suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE))
ns<-asNamespace("opal"); old<-new.env(parent=ns); sys.source(file.path(Sys.getenv("S"),"old1.R"),old); sys.source(file.path(Sys.getenv("S"),"old2.R"),old)
te<-new.env(parent=ns); ex<-parse("/home/user/opal-300/tests/testthat/test-engine-predict.R"); for(e in ex) if(is.call(e)&&identical(e[[1]],as.name("<-"))) eval(e,te)
toy_old<-function(x,family,theta,sd,eta){ k<-ncol(x); observed<-as.vector(t(x))
 f<-function(p){observed<-RTMB::OBS(observed); v<- -RTMB::dnorm(p$u,0,sd,log=TRUE)
  for(i in seq_len(nrow(x))){q<-exp(eta+p$u*seq_len(k)/k); q<-q/sum(q); y<-observed[(i-1L)*k+seq_len(k)]
   v<-v-switch(family,old$.opal_dmultinom(y,prob=q,log=TRUE,size=sum(x[i,])),old$.opal_ddirichlet(y,alpha=theta*q,log=TRUE),old$.opal_ddirmult(y,size=sum(x[i,]),alpha=theta*q,log=TRUE))}
  v+p$fixed^2}
 o<-RTMB::MakeADFun(f,list(fixed=0,u=0),random="u",silent=TRUE); o$fn()
 rows<-lapply(seq_len(nrow(x)),function(i) list(family=family,include=TRUE,observed=x[i,],predicted=exp(eta),concentration=theta,lambda=1,observation_index=(i-1L)*k+seq_len(k)))
 left<-t(apply(x,1,function(v) rev(cumsum(rev(v))))); sub<-which(as.vector(t(left>0&col(x)<k)))
 suppressWarnings(old$.opal_osa_composition(o,"observed",rows,sub))}
fam<-c("multinomial","dirichlet","dirichlet_multinomial"); set.seed(9)
for(fa in 1:3){ worst<-0;n<-0;bl<-0
 for(r in 1:25){K<-sample(3:6,1); eta<-rnorm(K,0,1.2); th<-exp(runif(1,0,5)); sd<-exp(runif(1,-1.5,.7))
  x<-t(sapply(1:3,function(i){q<-exp(eta+rnorm(1,0,sd)*seq_len(K)/K); if(fa==2){q<-rgamma(K,th*q/sum(q))+1e-9;q/sum(q)}else as.numeric(rmultinom(1,sample(c(1,8,40,200),1),if(fa==3)rgamma(K,th*q/sum(q))+1e-12 else q))}))
  m<-te$predict_model(x,fam[fa],th,sd,eta)
  s<-sample(1e6,1); set.seed(s); a<-te$predict_table(m); a<-a[m$data$table$drawn,]
  set.seed(s); b<-toy_old(x,fa,th,sd,eta)
  conc<-a$reason=="concentration below 1e-4"
  if(!identical(is.na(a$residual)[!conc],is.na(b$residual)[!conc])) print(cbind(a[4:7],b))
  worst<-max(worst,abs(a$residual-b$residual),na.rm=TRUE); n<-n+nrow(a);bl<-bl+sum(is.na(a$residual))}
 cat(fam[fa],"residuals",n,"blank",bl,"largest difference",worst,"\n")}
worst<-0;n<-0;bl<-0
for(r in 1:40){k<-6;sd<-exp(runif(1,-4,0));su<-exp(runif(1,-2,.7));b<-runif(k,.3,1.5);y<-log(exp(b*rnorm(1,0,su))+1)+rnorm(k,0,sd*sample(c(1,1,1,5),k,TRUE))
 a<-te$index_residuals(y,sd,su,b)
 f<-function(p){cpue_log_obs<-RTMB::OBS(cpue_log_obs); -sum(RTMB::dnorm(cpue_log_obs,log(exp(b*p$u)+1)+old$.opal_osa_scale$index_shift,sd,log=TRUE))-RTMB::dnorm(p$u,0,su,log=TRUE)}
 cpue_log_obs<-y; o<-RTMB::MakeADFun(f,list(u=0),random="u",silent=TRUE);o$fn(); q<-suppressWarnings(old$.opal_osa_index(o,1:k))
 if(!identical(is.na(a$residual),is.na(q$residual))) print(cbind(a,q))
 worst<-max(worst,abs(a$residual-q$residual),na.rm=TRUE); n<-n+k;bl<-bl+sum(is.na(a$residual))}
cat("index residuals",n,"blank",bl,"largest difference",worst,"\n")
