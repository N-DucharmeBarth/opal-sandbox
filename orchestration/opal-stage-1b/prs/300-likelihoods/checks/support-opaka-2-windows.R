suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE))
x <- readRDS("/tmp/opaka-support/opaka.rds"); e<-x$e; r<-e$composition_records; p<-x$p
P <- lapply(.opal_composition_expected(r,.opal_engine(p,e),e),`[[`,"p")
tab<-x$d$table; k<-which(tab$drawn); one<-lapply(k,function(i){ s<-match(tab$record[i],r$record); y<-e$comp_obs[r$obs_start[s]:r$obs_end[s]]; b<-tab$bin[i]; left<-sum(y[b:length(y)]); q<-P[[s]][b]/sum(P[[s]][b:length(y)]); list(cell=tab$cell[i],obs=y[b],left=left,q=q)})
D<-do.call(rbind,lapply(one,as.data.frame)); cat("residuals",nrow(D),"fish left quantiles",quantile(D$left),"\n")
nw<-function(tolt,infl) t(mapply(function(obs,left,q){ s<-0:left; l<-dbinom(s,left,q,log=TRUE); if(infl>1){m<-left*q; v<-m*(1-q)*infl; ab<-max((left-infl)/(infl-1),1e-3); a<-ab*q;b<-ab*(1-q); if(left>infl) l<-lchoose(left,s)+lbeta(s+a,left-s+b)-lbeta(a,b)}
 lo<-l[obs+1]; walk<-1; for(dir in c(-1,1)){j<-obs; repeat{j<-j+dir; if(j<0) break; walk<-walk+1; if(j>left) break; if(abs(l[j+1]-lo)>25) break}}
 # window: every count within `tolt` of the observed one or of the largest
 keep<-which(l>=min(lo,max(l))-tolt); c(walk=walk,w=diff(range(keep))+1,lo=min(keep)-1)},D$obs,D$left,D$q))
for(inf in c(1,1.5,2,3)) for(tl in c(25,16)) {n<-nw(tl,inf); cat("inflation",inf,"tolerance",tl,"| walk evaluations",sum(n[,"walk"]),"own windows",sum(n[,"w"]),"quantiles",quantile(n[,"w"],c(0,.25,.5,.75,.9,1)),"\n")
 # contiguous calls: cost = overhead O + sum(1+W); DP over the cells in order
 for(O in c(20,50)){ W<-n[,"w"]; m<-length(W); f<-c(0,rep(Inf,m)); fr<-integer(m); for(i in 1:m){mx<-0; for(j in i:max(1,i-250)){mx<-max(mx,W[j]); c1<-f[j]+O+(i-j+1)*(1+mx); if(c1<f[i+1]){f[i+1]<-c1; fr[i]<-j}}}; calls<-0; i<-m; ev<-0; while(i>0){calls<-calls+1; i<-fr[i]-1}
  cat("   overhead",O,": calls",calls,"evaluations",f[m+1]-O*calls,"total",f[m+1],"\n")}}
hi<-n[,"lo"]+n[,"w"]; cat("supports lo:hi without offset, single call:", (max(D$left)+2)*nrow(D),"\n"); saveRDS(D,"/tmp/opaka-support/opaD.rds")
z<-qnorm(pbinom(D$obs-.5*0,D$left,D$q)); print(quantile(z))
