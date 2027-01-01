.libPaths(c("/home/user/lib-fix",.libPaths())); suppressPackageStartupMessages(library(RTMB))
a<-commandArgs(TRUE); sc<-a[1]; s1<-as.integer(a[2]); s2<-as.integer(a[3]); sig<-as.numeric(a[4]); catchlev<-as.numeric(a[5])
ny<-30L; A<-10L; M<-.25; S<-exp(-M); age<-1:A; w<-(1-exp(-.3*(age+.5)))^3; mat<-1/(1+exp(-(age-3)*2)); sel<-list(f=1/(1+exp(-(age-2.5)*1.5)),i1=1/(1+exp(-(age-2)*2)),i2=1/(1+exp(-(age-4)*1.5))); h<-.75
L<-S^(0:(A-1)); L[A]<-L[A]/(1-S); phi<-sum(L*w*mat)
catch<-catchlev*c(seq(.2,1,length.out=12),rep(1,6),seq(.95,.45,length.out=12))
walk<-function(lB0,eps,sg=sig){"c"<-ADoverload("c");"[<-"<-ADoverload("[<-"); B0<-exp(lB0);R0<-B0/phi;al<-4*h*R0/(5*h-1);be<-B0*(1-h)/(5*h-1);N<-R0*L;V1<-V2<-SB<-AD(numeric(ny));pen<-0
 for(y in 1:ny){ SBy<-sum(N*w*mat); SB[y]<-SBy; N[1]<-al*SBy/(be+SBy)*exp(eps[y]-.5*sg^2)
  V1[y]<-sum(N*w*sel$i1);V2[y]<-sum(N*w*sel$i2); u<-catch[y]/(sum(N*w*sel$f)+1e-6)
  e<-.005; k<-1/(1+e*logspace_add(0,(u/.95-1)/e)); pen<-pen+.5*(log(k)/.05)^2; Z<-N*(1-u*k*sel$f)*S; N<-c(Z[1]*0,Z[1:(A-2)],Z[A-1]+Z[A]) }
 list(V=list(V1,V2),SB=SB,pen=pen)}
idx<-if(sc=="two") list(1:30,16:30) else if(sc=="late") list(NULL,16:30) else list(1:30,NULL); sdi<-c(.2,.25); use<-which(lengths(idx)>0)
tB0<-1000; qt<-c(.002,.004); ps<-NULL
make<-function(obs,unit,int){ f<-function(p){sg<-exp(p$ls); W<-walk(p$lB0,p$eps,sg); nll<-W$pen-sum(dnorm(p$eps,0,sg,log=TRUE)); for(j in seq_along(use)){v<-W$V[[use[j]]][idx[[use[j]]]]; eta<-log(v); if(unit=="c") eta<-eta-log(mean(v)); nll<-nll-sum(dnorm(obs[[j]],p$lq[j]+eta,sdi[use[j]],log=TRUE))}; d<-W$SB[ny]; lSB<-log(d); ADREPORT(lSB); nll}
 W0<-walk(log(tB0)*1,rep(0,ny)); cc<-sapply(use,function(j) log(mean(as.numeric(W0$V[[j]])[idx[[j]]]))); MakeADFun(f,list(lB0=log(tB0),ls=log(sig),eps=rep(0,ny),lq=log(qt[use])+if(unit=="c")cc else 0),random=c("eps",if(int)"lq"),silent=TRUE)}
fit<-function(obs,unit,int){ r<-make(obs,unit,int); b<-NULL; rec<-c()
 for(m in c(1.6,4)){ p<-r$par; p["lB0"]<-log(tB0*m); if(!int){ # q at the level for that stock
   W<-walk(p[["lB0"]],rep(0,ny)); k<-names(p)=="lq"; p[k]<-sapply(seq_along(use),function(j){v<-as.numeric(W$V[[use[j]]])[idx[[use[j]]]]; mean(obs[[j]])-if(unit=="c") mean(log(v))-log(mean(v)) else mean(log(v))})}
  r$env$value.best<-Inf; r$env$last.par.best[r$env$random]<-if(int) c(rep(0,ny),sapply(seq_along(use),function(j)mean(obs[[j]])-if(unit=="c")0 else log(mean(as.numeric(walk(p[["lB0"]],rep(0,ny))$V[[use[j]]])[idx[[use[j]]]])))) else 0
  o<-tryCatch(suppressWarnings(nlminb(p,r$fn,r$gr,lower=c(lB0=log(100),ls=log(.05),lq=-Inf)[names(p)],upper=c(lB0=log(tB0*50),ls=log(3),lq=Inf)[names(p)],control=list(iter.max=300,eval.max=400))),error=function(e)NULL); rec<-c(rec,if(is.null(o)) NA else o$objective); if(!is.null(o)&&is.finite(o$objective)&&(is.null(b)||o$objective<b$objective)) b<-o}
 if(is.null(b)) return(NULL); r$fn(b$par); g<-max(abs(r$gr(b$par))); sd<-tryCatch(sdreport(r,b$par),error=function(e)NULL); ok<-!is.null(sd)&&isTRUE(sd$pdHess); x<-if(ok) summary(sd,"report") else matrix(NA,1,2)
 data.frame(ls=b$par[["ls"]],lB0=b$par[["lB0"]],se=if(ok) sqrt(sd$cov.fixed["lB0","lB0"]) else NA,lSB=x[1,1],seSB=x[1,2],obj=b$objective,g=g,spread=diff(range(rec,na.rm=TRUE)))}
out<-NULL; t0<-proc.time()[[3]]
for(s in s1:s2){set.seed(7000+s); eps<-rnorm(ny,0,sig); W<-walk(log(tB0),eps); W<-list(V=lapply(W$V,as.numeric),SB=as.numeric(W$SB),pen=as.numeric(W$pen))
 if(W$pen>1e-4){out<-rbind(out,data.frame(set=s,form="collapsed",ls=NA,lB0=NA,se=NA,lSB=NA,seSB=NA,obj=NA,g=NA,spread=NA,tSB=NA,dep=NA,t=NA));next}
 obs<-lapply(use,function(j) log(qt[j])+log(W$V[[j]][idx[[j]]])+rnorm(length(idx[[j]]),0,sdi[j]))
 for(fo in c("centred","uncentred","integrated","integrated_c")){ if(fo=="integrated_c"&&s>s1+4) next
  t<-system.time(z<-fit(obs,if(fo%in%c("centred","integrated_c"))"c" else "u",grepl("int",fo)))[[3]]; if(!is.null(z)) out<-rbind(out,cbind(set=s,form=fo,z,tSB=log(W$SB[ny]),dep=W$SB[ny]/tB0,t=t))}
 saveRDS(out,sprintf("%s-%g-%g-%d.rds",sc,sig,catchlev,s1))}
cat("done",proc.time()[[3]]-t0,"\n")
