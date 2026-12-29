library(opal); se <- opal:::.opal_sigma_search; away<-opal:::.opal_sigma_away
set.seed(42); lim<-log(c(.05,3)); N<-2500; out<-vector("list",N)
for(i in 1:N){ n<-sample(c(10,30,60,100),1)
 k<-sample(1:3,1); type<-sample(c("cub","sat","rand"),1)
 # smooth random curve: sum of few gaussians + line
 g<-seq(lim[1],lim[2],length=400)
 a<-runif(4,-.4,.4); m<-runif(4,-3.2,1.3); w<-runif(4,.4,1.5); l<- -runif(1,0,.5); z<-runif(1,-3,1)
 f<-function(v) l*(v-z)+sum(a*exp(-((v-m)/w)^2))
 lag<-runif(1,0,.6)          # b lags: effect of b on the change
 rate<-runif(1,.5,1)
 ev<-function(v,state){ b<-state; ch<-f(v)+ .2*lag*(b-v)*exp(-abs(v)); list(change=max(ch,log(sqrt(.25))),b_change=min(1,.5*rate*abs(v-b)),n=n,state=b+rate*(v-b))}
 st<-log(runif(1,.1,1.5))
 r<-se(ev,st,st,lim,1e-3,40)
 y<-vapply(g,f,0); dn<-g[which(y[-400]>0&y[-1]<=0)]; up<-g[which(y[-400]<0&y[-1]>=0)]
 # slopes at the true zeros
 h<-1e-4; sl<-vapply(dn,function(v)(f(v+h)-f(v-h))/2/h,0); info<- -2*n*sl>=1
 true<-r$outcome=="settled" && length(dn) && min(abs(dn-r$value))<.02
 out[[i]]<-data.frame(outcome=r$outcome,true=true,ndown=length(dn),ninf=sum(info),err=if(length(dn))min(abs(dn-r$value)) else NA,nref=r$n_refits,nup=length(up),turn=any(r$path$implied<r$path$sigma_r,na.rm=TRUE)&&any(r$path$implied>r$path$sigma_r,na.rm=TRUE),warn=r$outcome=="settled"&&length(away(r$path,r$value))>0,start=st,val=r$value)
}
d<-do.call(rbind,out); print(table(d$outcome,paste0("answers=",pmin(d$ninf,2))))
cat("settled, no true zero within .02:",sum(d$outcome=="settled"&!d$true),"\n"); print(head(d[d$outcome=="settled"&!d$true,],10))
cat("settled with 2+ down zeros: ",sum(d$outcome=="settled"&d$ndown>1)," warned ",sum(d$warn&d$ndown>1),"; warned with 1:",sum(d$warn&d$ndown==1),"\n")
print(summary(d$nref)); 
z<-d[d$warn&d$ndown==1,]; cat("false warning (1 answer):",nrow(z)," of which with an up-crossing (other side runs to a limit):",sum(z$nup>0),"\n")
z<-d[d$outcome%in%c("collapsed","upper_limit")&d$ninf>0,]; cat("limit error though an informed answer exists:",nrow(z),"; refits on the path pointed both ways:",sum(z$turn),"\n"); print(head(z,4))
