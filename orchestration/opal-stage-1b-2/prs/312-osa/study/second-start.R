source("common.R"); ns<-new.env(parent=asNamespace("opal"))
for(e in parse("/home/user/opal/tests/testthat/test-engine-predict.R")) if(is.call(e)&&identical(e[[1]],as.name("<-"))&&deparse(e[[2]])[1]%in%c("predict_model","predict_ends")) eval(e,ns)
ug<-seq(-9,9,length.out=6001); a<-as.integer(commandArgs(TRUE)); all<-NULL; t0<-proc.time()[3]
for(s in a[1]+seq_len(a[2])){ if(proc.time()[3]-t0>75) break; set.seed(s); K<-4; S<-3; base<-matrix(rnorm(S*K),S); load<-matrix(rnorm(S*K,0,3),S); sd<-runif(1,.3,2); n<-sample(c(20,100,300),1); u<-rnorm(1,0,sd)*1.5
 num<-function(u,i) exp(base[i,]+load[i,]*u); x<-t(sapply(1:S,function(i) as.numeric(rmultinom(1,n,num(u,i)))))
 lw<-dnorm(ug*sd,0,sd,log=TRUE); ex<-NULL
 for(i in 1:S){ L<-sapply(1:K,function(k) base[i,k]+load[i,k]*ug*sd); m<-apply(L,1,max); P<-exp(L-m); P<-P/rowSums(P); left<-n
  for(k in 1:(K-1)){ p<-pmax(P[,k],1e-300); q<-pmax(rowSums(P[,(k+1):K,drop=FALSE]),1e-300); lb<-function(c) lchoose(left,c)+c*log(p)+(left-c)*log(q)-left*log(p+q); if(left>0){ w<-lw-max(lw); pm<-sapply(0:left,function(c){v<-w+lb(c); m<-max(v); m+log(sum(exp(v-m)))}); ls<-function(v) if(length(v)) max(v)+log(sum(exp(v-max(v)))) else -Inf; j<-x[i,k]+1; ex<-rbind(ex,data.frame(i=i,k=k,exact=.opal_tail_residual(cbind(below=ls(pm[seq_len(j-1)]),at=pm[j],above=ls(pm[-seq_len(j)])),.5)))}; lw<-lw+lb(x[i,k]); left<-left-x[i,k]}}
 fit<-ug[which.max(lw)]*sd
 r<-lapply(c(fit,0,-fit,-2*sd,2*sd),function(st) tryCatch(ns$predict_ends(ns$predict_model(x,"multinomial",NA,sd,NULL,start=st,numbers=num)),error=function(e) NULL)); if(any(sapply(r,is.null))||nrow(r[[1]])!=nrow(ex)) next
 z<-sapply(r,function(q) ifelse(q$reason=="",q$z,NA)); colnames(z)<-c("fit","zero","flip","low","high"); all<-rbind(all,cbind(set=s,ex,z))}
saveRDS(all,paste0("art-",a[1],".rds")); e<-abs(all$fit-all$exact); wrong<-which(e>.3); right<-which(e<=.3); cat("n",nrow(all),"wrong",length(wrong),"blank",sum(is.na(all$fit)),"s",proc.time()[3]-t0,"\n")
for(st in c("zero","flip","low","high")){d<-!(abs(all[[st]]-all$fit)<=.1); d[is.na(d)]<-TRUE; cat(st,"notices",sum(d[wrong]),"of",length(wrong),"wrong; false alarms",sum(d[right]),"of",length(right),"\n")}
d<-!(abs(all$low-all$fit)<=.1&abs(all$high-all$fit)<=.1&abs(all$zero-all$fit)<=.1);d[is.na(d)]<-TRUE;cat("any of three notices",sum(d[wrong]),"false",sum(d[right]),"\n"); cat("size of shown, wrong:",round(sort(abs(all$fit[wrong])),1),"\n")
