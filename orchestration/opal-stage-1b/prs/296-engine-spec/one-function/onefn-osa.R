suppressMessages({library(RTMB);library(RTMBdist);library(opal)})
B<-60;K<-6;Ages<-30; set.seed(1)
key<-sapply(1:Ages,function(a){m<-20+100*(1-exp(-.12*a));p<-pnorm(seq(21,140,length=B),m,.08*m)-pnorm(seq(19,138,length=B),m,.08*m);p/sum(p)})
Nm<-matrix(exp(-.2*(1:Ages)),Ages,K)*exp(matrix(rnorm(Ages*K,0,.4),Ages,K))
sel<-function(q) 1/(1+exp(-(1:Ages-q[1])/exp(q[2])))
prob<-function(q,a=1e-8){ y<-key%*%(Nm*sel(q)); s<-rep(colSums(y),each=B); matrix((y/s+a)/(1+B*a),B) }     # batched product
prob1<-function(q,k,a=1e-8){y<-as.vector(key%*%(Nm[,k]*sel(q)));(y/sum(y)+a)/(1+B*a)}               # own event
q0<-c(5,0,log(30)); P0<-prob(q0); n<-runif(K,5,60)
Xdm<-sapply(1:K,function(k){g<-rgamma(B,30*P0[,k]);as.vector(rmultinom(1,ceiling(n[k]),g/sum(g)))*n[k]/ceiling(n[k])})   # fractional, true zeros
Xmn<-apply(Xdm,2,function(x)(x/sum(x)+1e-8)/(1+B*1e-8)*sum(x)); cat("zero cells DM",mean(Xdm==0)," MN",mean(Xmn==0),"\n")
## ONE function per likelihood; `cells` is data
d_mn<-function(x,n,p,cells=seq_along(x)){ if(inherits(x,c("simref","osa"))) return(RTMB::dmultinom(x,size=if(inherits(x,"simref"))floor(n+.5) else NULL,prob=p,log=TRUE))
  x<-x[cells]; lgamma(n+1)-sum(lgamma(x+1))+sum(x*log(p[cells])) }
d_dm<-function(x,n,al,A,cells=seq_along(x)){ if(inherits(x,"simref")) return(RTMBdist::ddirmult(x,floor(n+.5),al,log=TRUE)); if(inherits(x,"osa")) return(opal:::.opal_ddirmult(x,n,al,log=TRUE))
  x<-x[cells];a<-al[cells]; lgamma(n+1)+lgamma(A)-lgamma(n+A)+sum(lgamma(x+a)-lgamma(a)-lgamma(x+1)) }
nz<-function(X)lapply(1:K,function(k)which(X[,k]>0)); allc<-rep(list(1:B),K); nn<-colSums(Xdm)
mk<-function(dist,pred,form,skip){X<-if(dist=="mn")Xmn else Xdm; cl<-if(skip)nz(X) else allc
 function(p){ X<-as.vector(X); X<-OBS(X); q<-p$q; th<-exp(q[3]); nl<-0; P<-if(pred=="batched")prob(q)
  if(form=="vector"){ i<-which(as.vector(X)>0); x<-as.vector(X)[i]; if(dist=="mn") return(-sum(x*log(P[i]))-sum(lgamma(nn+1))+sum(lgamma(x+1))+0*th)
    a<-th*P[i]; return(-sum(lgamma(x+a)-lgamma(a)-lgamma(x+1))-sum(lgamma(nn+1))-K*lgamma(th)+sum(lgamma(nn+th)))}
  for(k in 1:K){pk<-if(pred=="batched")P[,k] else prob1(q,k); x<-X[(k-1)*B+1:B]
   nl<-nl-if(form=="now"){if(dist=="mn")RTMB::dmultinom(x,prob=pk,log=TRUE) else RTMBdist::ddirmult(round(x),sum(round(x)),th*pk,log=TRUE)} else if(dist=="mn")d_mn(x,nn[k],pk,cl[[k]])+0*th else d_dm(x,nn[k],th*pk,th,cl[[k]])}
  nl}}
run<-function(...){a<-list(...);o<-MakeADFun(mk(...),list(q=q0),silent=TRUE);g<-as.vector(o$gr(q0));f<-o$fn(q0)
 T<-nrow(MakeTape(function(q)mk(a[[1]],a[[2]],a[[3]],a[[4]])(list(q=q)),q0)$data.frame()); m<-replicate(5,system.time(for(i in 1:20)o$gr(q0+rnorm(3,0,1e-4)))[3])
 cat(sprintf("%-2s pred %-8s density %-7s skip %-5s | f %.8f | g %s | tape %8d | gradient %.2f ms\n",a[[1]],a[[2]],a[[3]],a[[4]],f,paste(signif(g,8),collapse=" "),T,median(m)*50)); invisible(o)}
Xdm<-sapply(1:K,function(k){g<-rgamma(B,30*P0[,k]);as.vector(rmultinom(1,40,g/sum(g)))}); nn<-colSums(Xdm)
z<-lapply(list(c("own",FALSE),c("batched",TRUE)),function(v){o<-MakeADFun(mk("dm",v[1],"one",as.logical(v[2])),list(q=q0),silent=TRUE);o$fn(q0)
 last<-as.vector(apply(Xdm,2,function(x){e<-rev(cumsum(rev(x)))==0;e[B]<-TRUE;e}))
 suppressWarnings(oneStepPredict(o,observation.name="X",method="oneStepGeneric",discrete=TRUE,range=c(0,Inf),subset=which(!last),trace=FALSE,seed=1))$residual})
cat("OSA n",length(z[[1]]),"finite",sum(is.finite(z[[1]])),"max diff plain vs batched+skip",max(abs(z[[1]]-z[[2]]),na.rm=TRUE),"SD",sd(z[[1]],na.rm=TRUE),"\n")
