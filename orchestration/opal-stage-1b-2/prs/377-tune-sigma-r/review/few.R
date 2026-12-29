library(opal); for(h in list.files("head/tests/testthat","^helper",full.names=TRUE)) try(source(h),silent=TRUE)
q<-function(e)suppressWarnings(suppressMessages(e))
one<-function(lab,fit,m,...){z<-tryCatch(q(opal_tune_sigma_r(fit,m,check=FALSE,...)),error=identity); if(inherits(z,"opal_obj")){r<-tuning(z);sl<-diff(log(r$probe$implied/r$probe$sigma_r))/diff(log(r$probe$sigma_r)); cat(lab,m,"OK",signif(r$sigma_r,4),"n",r$n_deviations,"se",signif(r$se_log_sigma_r,3),"approx",signif(1/sqrt(-2*r$n_deviations*sl),3),"refits",r$n_refits,"several",r$several,"\n")} else cat(lab,m,class(z)[1],substr(conditionMessage(z),1,230),"\n")}
a<-as.integer(commandArgs(TRUE)[1])
if(a==1) for(k in c(1,2,3,5)) for(sd in 1:3){ i<-tune_data(seed=sd); i$map$init_rdev_a<-factor(rep(NA,5)); mm<-rep(NA,30); mm[10+seq_len(k)]<-seq_len(k); i$map$rdev_y<-factor(mm); f<-q(tune_fit(i)); for(m in c("update","ss3")) one(paste("free",k,"seed",sd),f,m)}
if(a==2) for(cv in c(.2,.5,1,3)) for(sd in 1:4){ i<-tune_data(cv=cv,seed=sd); f<-q(tune_fit(i)); for(m in c("update","ss3")) one(paste("cv",cv,"seed",sd),f,m)}
if(a==3) { i<-tune_data(sd=.9,seed=3); f<-q(tune_fit(i)); for(m in c("update","ss3")) one("sd .9",f,m); b<-f$bounds; b$upper[grep("rdev",names(b$upper))]<-.5; f2<-q(tune_fit(i,bounds=b)); print(sum(f2$fit$opt$par>=.5-1e-6)); for(m in c("update","ss3")) one("devs at bound .5",f2,m)
 f3<-q(opal_fit(opal_obj(i$data,i$parameters,i$map),check=FALSE,n_passes=1L,control=list(iter.max=2,eval.max=3),newton_steps=0L)); for(m in c("update","ss3")) one("not converged start",f3,m)
 f4<-f; f4$data$bias_adj_y<-c(rep(0,8),rep(.8,14),rep(0,8)); i$data$bias_adj_y<-f4$data$bias_adj_y; f4<-q(tune_fit(i)); for(m in c("update","ss3")) one("block ramp",f4,m)
 for(st in c(.05,.1,3)) for(m in c("update","ss3")) one(paste("start",st),f,m,start=st) }
