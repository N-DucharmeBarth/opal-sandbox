# Random samples (3 of 4 bins, one random effect): shapes before each bin (now) and at the random effect fitted to all data (before).
S<-paste0(Sys.getenv("OUT",tempdir()),"/"); suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE))
l<-readLines("/home/user/opal-300/tests/testthat/test-engine-predict.R"); eval(parse(text=l[seq_len(grep("^# Values ---",l)-1)]))
now<-.opal_given_before; old<-eval(parse(text=gsub("seq_len(n) < table$cell[i]","seq_len(n) > 0",deparse(now),fixed=TRUE))); environment(old)<-asNamespace("opal"); stopifnot(!identical(body(old),body(now)))
part<-commandArgs(TRUE)[1]; N<-as.integer(commandArgs(TRUE)[2]); set.seed(31); out<-NULL
for(g in seq_len(N)){ d<-part; sd<-sample(c(.3,1,3,6),1); theta<-10^runif(1,-1,4); eta<-c(0,rnorm(3,0,2)); 
 u<-rnorm(1)*sd; q<-exp(eta+u*1:4/4); q<-q/sum(q)
 x<-t(vapply(1:3,function(i){v<-rgamma(4,theta*q)+1e-300; v<-v/sum(v); if(d=="dirichlet"){v<-pmax(v,1e-9);v/sum(v)} else as.numeric(rmultinom(1,sample(c(10,60,300),1),v))},numeric(4)))
 t<-lapply(list(now,old),function(f){.opal_given_before<-f; pm<-predict_model; environment(pm)<-environment(); s<-system.time({m<-pm(x,d,theta,sd,eta); r<-predict_table(m)})[3]; e<-predict_ends(m); list(r=r,s=s,e=e)})
 ex<-predict_exact(x,d,theta,sd,eta,8001); ok<-which(t[[1]]$r$reason!="constrained final bin"&t[[1]]$r$reason!="exhausted counts")
 up<-function(k) t[[k]]$e
 out<-rbind(out,data.frame(g,d,sd,theta,lo=ex[,1],hi=ex[,2],nl=up(1)$lower,nh=up(1)$upper,ol=up(2)$lower,oh=up(2)$upper,nr=t[[1]]$r$reason[ok],or=t[[2]]$r$reason[ok],ts=t[[1]]$s,to=t[[2]]$s))
 if(g%%10==0) saveRDS(out,paste0(S,"sim-",part,".rds"))}
saveRDS(out,paste0(S,"sim-",part,".rds"))
z<-function(p) qnorm(p); bad<-function(l,h) is.finite(l)&(pmax(abs(l-out$lo),abs(h-out$hi))>.01)
cat(part,"residuals",nrow(out),"off by >0.01 in probability, now",sum(bad(out$nl,out$nh)),"before",sum(bad(out$ol,out$oh)),"\n"); print(table(now=substr(out$nr,1,45),before=substr(out$or,1,45))); print(out[bad(out$nl,out$nh)|bad(out$ol,out$oh),-(13:14)],digits=3)
print(out[out$nr!=out$or,c("g","sd","theta","hi","nh","oh")],digits=4); w<-!duplicated(out$g); cat("s now",sum(out$ts[w]),"before",sum(out$to[w]),"\n")
