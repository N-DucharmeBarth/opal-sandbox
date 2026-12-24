set.seed(1); p<-c(.1,.2,.35,.25,.1)
lr<-function(o,n){x<-floor(o*n);r<-n-sum(x);if(r>0){k<-order(-(o*n-x))[seq_len(r)];x[k]<-x[k]+1};x}
pit<-function(x,p){n<-sum(x);z<-rep(NA,length(p)-1);l<-n;q<-1;for(j in 1:(length(p)-1)){if(l==0)break;pr<-min(p[j]/q,1);a<-pbinom(x[j]-1,l,pr);b<-pbinom(x[j],l,pr);z[j]<-qnorm(runif(1,a,b));l<-l-x[j];q<-q-p[j]};z}
go<-function(real,n,sub=FALSE){Z<-replicate(20000,{o<-rmultinom(1,real,p)[,1]/real; x<-if(sub)rmultinom(1,n,o)[,1] else lr(o,n); pit(x,p)}); z<-Z[!is.na(Z)]; c(mean=mean(z),sd=sd(z))}
for(real in c(5,50,500)) cat("real fish",real," 1 fish, largest bin:",round(go(real,1),2)," 1 fish drawn at random:",round(go(real,1,TRUE),2)," 7 fish rounded:",round(go(real,7),2),"\n")
