# Composition residuals of several recruitment deviations against integration on a grid.
# args: seed0, n data sets, D deviations, sigma, n fish, misfit SD, distribution
source("common.R"); a<-commandArgs(TRUE); seed0<-as.integer(a[1]); nset<-as.integer(a[2]); D<-as.integer(a[3]); sigma<-as.numeric(a[4]); nfish<-as.integer(a[5]); misfit<-as.numeric(a[6]); dist<-a[7]; out<-a[8]; hard<-length(a)>8; weak<-if(length(a)>9) as.numeric(a[10]) else 1; theta<-if(dist=="multinomial") NA else 5
K<-8L; A<-7L; Y<-3L                         # bins, ages, years with a sample
len<-if(hard) 20+80*(1-exp(-0.2*(0:(A-1)+0.5))) else 20+80*(1-exp(-0.35*(0:(A-1)+0.5))); edges<-c(-Inf,seq(30,90,length.out=K-1),Inf)
key<-sapply(seq_len(A),function(a) diff(pnorm(edges,len[a],(if(hard) 0.15 else 0.12)*len[a]))) # bin x age
surv<-exp(-0.4*(0:(A-1))); sel<-plogis(((0:(A-1))-1)/0.5)
# cohort born in year c (1..Y) has age y-c in year y; older ones have no deviation. Deviations: the last D cohorts up to year Y.
coh<-function(y) y-(0:(A-1))               # cohort at each age
dev<-function(y){ d<-coh(y)-(Y-D); ifelse(d>=1&d<=D,d,NA)}
basis<-lapply(seq_len(Y),function(y){ B<-matrix(0,K,D+1); for(ag in seq_len(A)){ j<-dev(y)[ag]; f<-if(is.na(j)) 1 else weak; if(is.na(j)) j<-D+1L; B[,j]<-B[,j]+key[,ag]*surv[ag]*sel[ag]*f}; B}) # numbers = B %*% c(exp(u),1)
g1<-(if(weak<1) 1.9 else 1)*seq(-5,5,length.out=if(D==2) 161 else if(D==3) 41 else 23)*sigma
G<-as.matrix(expand.grid(rep(list(g1),D))); lw0<-rowSums(dnorm(G,0,sigma,log=TRUE)); E<-cbind(exp(G),1)
P<-lapply(basis,function(B){ y<-E%*%t(B); y/rowSums(y)})
lbin<-function(x,left,p,q) if(dist=="multinomial") lchoose(left,x)+x*log(p)+(left-x)*log(q)-left*log(p+q) else {aa<-theta*p;b<-theta*q; lchoose(left,x)+lbeta(x+aa,left-x+b)-lbeta(aa,b)}
dims<-rep(length(g1),D)
modes<-function(lw){ L<-array(lw,dims); up<-array(TRUE,dims); for(d in seq_len(D)){ i<-slice.index(L,d); n<-dims[d]
  s<-prod(dims[seq_len(d-1)]); v<-as.vector(L); ii<-as.vector(i); hi<-rep(-Inf,length(v)); k<-which(ii<n); hi[k]<-v[k+s]; lo<-rep(-Inf,length(v)); k<-which(ii>1); lo[k]<-v[k-s]; up<-up&(v>=hi)&(v>=lo)}
  h<-sort(v[as.vector(up)],decreasing=TRUE); c(length(h), if(length(h)>1) h[1]-h[2] else NA)}
exact<-function(x){ r<-NULL; lw<-lw0; for(s in seq_len(Y)){ left<-sum(x[s,]); for(i in seq_len(K-1)){ p<-P[[s]][,i]; q<-rowSums(P[[s]][,(i+1):K,drop=FALSE])
  if(left>0){ m<-modes(lw); w<-exp(lw-max(lw)); w<-w/sum(w); keep<-w>1e-14; pm<-vapply(0:left,function(c) sum(w[keep]*exp(lbin(c,left,p[keep],q[keep]))),1)
   j<-x[s,i]+1; l<-log(cbind(below=sum(pm[seq_len(j-1)]),at=pm[j],above=sum(pm[-seq_len(j)]))); r<-rbind(r,data.frame(s=s,i=i,left=left,x=x[s,i],exact=.opal_tail_residual(l,0.5),nmode=m[1],gap=m[2]))}
  lw<-lw+lbin(x[s,i],left,p,q); left<-left-x[s,i]}}; r}
model<-function(x,start){ data<-NULL; obs<-lapply(seq_len(Y),function(i) x[i,]); n<-rowSums(x)
 rec<-data.frame(record=1:Y,accumulator=1:Y,partition_set=1L,n=n,scheme=1L,obs_start=K*(0:(Y-1))+1L,obs_end=K*(1:Y),distribution=dist,constant=0,constant_form="proportions",dispersion=if(dist=="multinomial") NA else 1L,biology=1L,lambda=1,fleet="f",type="length",year=1:Y)
 rec[c("cells","log_norm")]<-.opal_composition_constants(obs,n,rep(FALSE,Y)); data<-.opal_residual_data(rec,unlist(obs))
 inputs<-list(schemes=list(list(rebin=diag(K))),partition_sets=list(all=1L),random="u",map=list(),composition_records=data$records,comp_obs=data$comp_obs)
 inputs$composition_records$logit<-.opal_logits(data$records,data$comp_obs)
 num<-function(u,i) basis[[i]]%*%c(exp(u),1)
 objective<-function(p,inputs){ "c"<-RTMB::ADoverload("c"); comp_obs<-inputs$comp_obs; comp_obs<-RTMB::OBS(comp_obs); y<-lapply(1:Y,function(i){y<-basis[[i]][,seq_len(D),drop=FALSE]%*%exp(p$u)+basis[[i]][,D+1]; dim(y)<-c(K,1L); y})
  walk<-list(compositions=y,biology=list(list(key=engine_key(diag(K))))); sum(.opal_composition_terms(comp_obs,walk,list(log_lf_tau=log(theta)),inputs))-sum(RTMB::dnorm(p$u,0,sigma,log=TRUE))+p$fixed^2}
 par<-list(u=start,fixed=0); ob<-RTMB::MakeADFun(function(p) objective(p,inputs),par,random="u",silent=TRUE)
 ob<-.opal_observe_logits(ob,inputs$composition_records)
 b<-.opal_given_before(inputs,objective,par,ob$env$obs$comp_obs,data,function(q) list(p=lapply(1:Y,function(i){y<-as.numeric(basis[[i]]%*%c(exp(q$u),1)); y/sum(y)}),theta=lapply(1:Y,function(i) if(dist!="multinomial") theta)))
 list(data=data,object=ob,p=b$p,theta=b$theta)}
res<-function(x,start){ m<-model(x,start); k<-which(m$data$table$drawn); q<-.opal_predict_compositions(m$object,m$data,m$p,m$theta)(k); z<-.opal_tail_residual(as.matrix(q[1:3]),0.5); z[q$reason!=""]<-NA; data.frame(s=m$data$table$record[k],i=m$data$table$bin[k],z=z,reason=q$reason)}
all<-NULL; t0<-proc.time()[3]; cost<-0
for(b in seq_len(nset)){ set.seed(seed0+b); u<-rnorm(D,0,sigma); x<-t(vapply(1:Y,function(i){p<-as.numeric(basis[[i]]%*%c(exp(u),1))*exp(rnorm(K,0,misfit)); p<-p/sum(p); if(dist!="multinomial"){g<-rgamma(K,theta*p);p<-pmax(g/sum(g),1e-12)}; as.numeric(rmultinom(1,nfish,p))},numeric(K)))
 if(hard){ j<-sample(Y,1); ct<-runif(1,1,K); x[j,]<-as.numeric(rmultinom(1,nfish,dnorm(1:K,ct,0.8)+1e-3)) }
 e<-exact(x); # start: the fit to all data, as opal_osa() does
 L<-lw0; for(s in 1:Y) L<-L+ (if(dist=="multinomial") as.numeric(log(P[[s]])%*%x[s,]) else rowSums(sapply(1:K,function(i) lgamma(x[s,i]+theta*P[[s]][,i])-lgamma(theta*P[[s]][,i]))))
 fit<-G[which.max(L),]
 t1<-proc.time()[3]; r<-tryCatch(res(x,fit),error=function(e){message(e$message);NULL}); cost<-cost+proc.time()[3]-t1; if(is.null(r)) next
 r0<-tryCatch(res(x,rep(0,D)),error=function(e) NULL); rf<-tryCatch(res(x,-fit),error=function(e) NULL); rp<-tryCatch(res(x,rep(-2*sigma,D)),error=function(e) NULL)
 e<-e[match(paste(r$s,r$i),paste(e$s,e$i)),]; all<-rbind(all,cbind(set=seed0+b,e,z=r$z,z0=r0$z,zf=rf$z,zp=rp$z)); if(b%%5==0){ saveRDS(all,out); cat(b,nrow(all),round(proc.time()[3]-t0),"s; opal",round(cost),"wrong>0.3:",sum(abs(all$z-all$exact)>0.3,na.rm=TRUE),"\n"); flush(stdout())}}
saveRDS(all,out)
