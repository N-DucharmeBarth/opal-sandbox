# Best case of calls with one support each: the support is known beforehand (plug-in), consecutive residuals only.
D<-readRDS("/tmp/opaka-support/opaD.rds"); m<-nrow(D)
win<-function(tolt,infl) t(mapply(function(obs,left,q){s<-0:left; l<-dbinom(s,left,q,log=TRUE); if(infl>1&&left>infl){ab<-(left-infl)/(infl-1);a<-ab*q;b<-ab*(1-q);l<-lchoose(left,s)+lbeta(s+a,left-s+b)-lbeta(a,b)}; k<-s[l>=min(l[obs+1],max(l))-tolt]; range(k)},D$obs,D$left,D$q))
dp<-function(w,O){f<-c(0,rep(Inf,m)); fr<-integer(m); for(i in 1:m){a<-Inf;b<--Inf; for(j in i:max(1,i-300)){a<-min(a,w[j,1]);b<-max(b,w[j,2]); c1<-f[j]+O+(i-j+1)*(2+b-a); if(c1<f[i+1]){f[i+1]<-c1;fr[i]<-j}}}
 i<-m; g<-list(); while(i>0){g<-c(list(fr[i]:i),g); i<-fr[i]-1}; g}
walk<-27993+m
for(tl in c(25,16)) for(inf in c(1,1.5)) for(O in c(25,50)) { w<-win(tl,inf); g<-dp(w,O); ev<-sum(vapply(g,function(k) length(k)*(2+max(w[k,2])-min(w[k,1])),1)); cat("tolerance",tl,"inflation",inf,"call =",O,"evaluations: calls",length(g),"evaluations",ev,"| with calls",ev+O*length(g),"| ends check adds",3*m+O,"to",3*m+O*length(g),"| walk",walk+O,"| ratio",round((ev+O*length(g)+3*m+O)/(walk+O),2),"\n")}
w<-win(25,1); g<-dp(w,30); saveRDS(list(w=w,g=g),"/tmp/opaka-support/opag.rds")
i<-order(lengths(g)); print(quantile(lengths(g))); u<-t(sapply(g,function(k) c(first=k[1],n=length(k),lo=min(w[k,1]),hi=max(w[k,2]),out=max(abs(qnorm(pmin(pmax(pbinom(D$obs[k],D$left[k],D$q[k]),1e-300),1-1e-16))))))); print(u[seq(1,nrow(u),length.out=40),])
