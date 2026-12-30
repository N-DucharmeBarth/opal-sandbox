# own route: own tape over opal_model(), own Newton optimiser, no function of the branch
suppressMessages({library(opal);library(RTMB)}); q<-function(e)suppressWarnings(suppressMessages(e))
a<-q(opal_read(system.file("extdata","opaka_quickstart_fit.rds",package="opal"))); dat<-a$data; map<-a$map; map$log_sigma_r<-factor(NA)
p0<-a$fit$parameters; lo<-a$bounds$lower; up<-a$bounds$upper; keep<-!grepl("log_sigma_r",names(lo)); lo<-unname(lo[keep]); up<-unname(up[keep])
mk<-function(s,b){d<-dat; ny<-length(p0$rdev_y); d$bias_adj_y<-b[1:ny]; d$init_bias_adj_a<-b[-(1:ny)]; p<-p0;p$log_sigma_r[]<-log(s); q(MakeADFun(opal:::cmb(opal_model,d),p,map=map,silent=TRUE))}
fit<-function(s,b,st){o<-mk(s,b); r<-nlminb(st,o$fn,o$gr,o$he,lower=lo,upper=up,control=list(eval.max=2000,iter.max=2000,rel.tol=1e-15)); H<-o$he(r$par); g<-o$gr(r$par); act<-(r$par<=lo+1e-7|r$par>=up-1e-7)&abs(g)>1e-3
 V<-matrix(0,length(g),length(g)); V[!act,!act]<-solve(H[!act,!act]); list(o=o,par=r$par,f=r$objective,g=max(abs(g[!act])),se=sqrt(diag(V)),nact=sum(act))}
o0<-mk(.52,rep(1,length(p0$rdev_y)+length(p0$init_rdev_a))); nm<-names(o0$par); D<-nm%in%c("rdev_y","init_rdev_a"); n<-sum(D); st0<-unname(a$fit$opt$par[names(a$fit$opt$par)!="log_sigma_r"])
settle<-function(s,st,b=rep(.8,n)){for(k in 1:60){f<-fit(s,b,st);b1<-pmin(pmax(1-f$se[D]^2/s^2,0),1);e<-max(abs(b1-b));st<-f$par;if(e<1e-6)break;b<-b1};c(f,list(b=b,k=k))}
# SS3 objective at a fixed b: everything but opal's penalty, + sum(b) log s + S/2s^2
ss3<-function(s,b,st){f<-fit(s,b,st);S<-sum(f$par[D]^2); f$f - n*(log(s)+log(2*pi)/2) + sum(b)*log(s)}
res<-t(sapply(c(.3,.35,.4,.42,.44,.46,.48,.5,.52,.55,.6,.7),function(s){f<-settle(s,st0);dv<-f$par[D]; h<-.01
 g<-(ss3(s*exp(h),f$b,f$par)-ss3(s*exp(-h),f$b,f$par))/2/h
 c(s=s,implied=sqrt(var(dv)+mean(f$se[D]^2)),implied_n=sqrt(sum(dv^2+f$se[D]^2)/n),meandev=mean(dv),sumb=sum(f$b),ss3slope=g,grad=f$g,act=f$nact)})); print(signif(res,5))
z<-function(y,x)approx(y,x,0)$y; cat("n",n,"\nown update",exp(z(log(res[,2]/res[,1]),log(res[,1]))),"\nown update, mean(dev^2) divisor n",exp(z(log(res[,3]/res[,1]),log(res[,1]))),"\nown ss3",exp(z(-res[,6],log(res[,1]))),"\n")
for(m in c("update","ss3")){t<-system.time(x<-q(opal_tune_sigma_r(a,m,check=FALSE)))[3];r<-x$fit$diagnostics$sigma_r_tuning;cat("package",m,r$sigma_r,"se",r$se_log_sigma_r,"refits",r$n_refits,"B0",opal_report(x)$B0,t,"s\n")}
