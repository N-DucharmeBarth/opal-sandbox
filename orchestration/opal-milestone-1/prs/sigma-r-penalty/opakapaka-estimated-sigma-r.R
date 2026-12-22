.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-combo",.libPaths())); suppressMessages(library(opal))
a<-opal_read(system.file("extdata","opaka_quickstart_fit.rds",package="opal"))
cat("sigma_R in fit",exp(a$fit$parameters$log_sigma_r)," b in data:",head(a$data$bias_adj_y,3),"has_init_dev",any(!is.na(a$map$init_rdev_a)),"\n")
cat("n rdev",length(a$parameters$rdev_y),"\n")
B<-function(x) exp(x$fit$parameters$log_B0)
t0<-Sys.time(); mt<-methot_taylor_ramp(a); cat("b range",range(mt$b_y)," mean",mean(mt$b_y)," sum",sum(mt$b_y),"\n"); print(round(mt$b_y,2)); print(mt$ramp)
ad<-suppressMessages(opal_bias_adjust(a)); cat("B0 b=1",B(a)," adjusted",B(ad)," change%",100*(B(ad)/B(a)-1),"max_change",ad$fit$diagnostics$bias_adjustment$max_change," secs",format(Sys.time()-t0),"\n")
# estimate sigma_R: opal's penalty, then SS3's (n -> sum b), b iterated
m<-a$map; m$log_sigma_r<-NULL
run<-function(ss3,k=6){ x<-suppressMessages(opal_update(a,map=m,bounds=NULL)); d<-x$data; b<-rep(1,length(x$parameters$rdev_y)); out<-NULL
 for(i in 1:k){ x2<-suppressMessages(opal_update(x,data=modifyList(d,list(bias_adj_y=b)))); o<-opal_rtmb(x2,fresh=TRUE)
  w<-if(ss3) length(b)-sum(b) else 0; j<-which(names(o$par)=="log_sigma_r")
  fn<-function(p) o$fn(p)-w*p[j]; gr<-function(p){g<-as.vector(o$gr(p)); g[j]<-g[j]-w; g}
  st<-if(i==1) o$par else op$par; lo<-rep(-Inf,length(st)); lo[j]<-log(.02); up<-rep(Inf,length(st)); up[j]<-log(3)
  op<-nlminb(st,fn,gr,lower=lo,upper=up,control=list(eval.max=2000,iter.max=2000)); H<-o$he(op$par); V<-solve(H)
  s<-exp(op$par[j]); r<-which(names(op$par)=="rdev_y"); bn<-pmin(pmax(1-diag(V)[r]/s^2,0),1)
  out<-rbind(out,c(iter=i,sigma=unname(s),B0=unname(exp(op$par[names(op$par)=="log_B0"])),sumb=sum(b),maxgr=max(abs(gr(op$par))))); if(length(bn)==length(b)) b<-bn else stop("map") }
 out}
print(tryCatch(run(FALSE),error=function(e) conditionMessage(e))); print(tryCatch(run(TRUE),error=function(e) conditionMessage(e)))
