# toy: penalised MLE of sigma_R, full n*log(sigma) (opal) vs sum(b)*log(sigma) (SS3), y = r + e
set.seed(1); f<-function(n=60,sr=.6,se,R=300){o<-replicate(R,{r<-rnorm(n,0,sr);y<-r+rnorm(n,0,se)
 pen<-function(ls,b) {s<-exp(ls); rh<-y*s^2/(s^2+se^2); sum((y-rh)^2)/(2*se^2)+sum(rh^2)/(2*s^2)+n*b*ls}
 g<-seq(log(.05),log(3),length=600); full<-sapply(g,pen,b=1)
 # local minimum with the largest sigma, if any
 lm<-function(v){i<-which(diff(sign(diff(v)))==2)+1; if(length(i)) exp(g[max(i)]) else NA}
 s<-.6; for(k in 1:40){b<-1-(1/(1/se^2+1/s^2))/s^2; v<-lm(sapply(g,pen,b=b)); if(is.na(v)) {s<-NA;break}; s<-v}
 c(full=lm(full),sumb=s)}); c(se=se,rowMeans(o,na.rm=TRUE),no_min=rowMeans(is.na(o)))}
print(round(t(sapply(c(.1,.2,.3),function(s) f(se=s))),3))
