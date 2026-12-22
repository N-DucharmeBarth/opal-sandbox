suppressWarnings({
# How well each composition form recovers a known SD (4.00) of a 40-bin normal length distribution
e <- new.env(); sys.source("R/prep-lf.R", e); int <- e$.opal_integerize_composition
k<-40; prob<-function(s){p<-diff(pnorm(seq(.5,k+.5),20.5,s));p/sum(p)}; P<-prob(4); fl<-function(p,a)(p+a)/(1+length(p)*a)
mn<-function(o,p)-sum(ifelse(o>0,o*log(p),0))
dm<-function(x,p,th){n<-sum(x);-(lgamma(th)-lgamma(n+th)+sum(ifelse(x>0,lgamma(x+th*p)-lgamma(th*p),0)))}
est<-function(f)optimize(f,c(1,9),tol=1e-9)$minimum
set.seed(1)
cat("Mean estimated SD over 200 samples of 1000 fish; truth 4.00\n")
for(a in c(1e-8,1e-3)) for(th in c(20,1000)) for(n in c(5,20,50,200,1000)){R<-replicate(200,{x<-rmultinom(1,1000,P)[,1];p<-fl(x/1000,a);y<-int(p,n)$counts
 c(mult_pred_only=est(\(s)mn(x,fl(prob(s),a))),mult_both=est(\(s)mn(n*p,fl(prob(s),a))),dm_rounded=est(\(s)dm(y,fl(prob(s),a),th)),dm_unrounded=est(\(s)dm(n*p,fl(prob(s),a),th)))})
 cat("a",a,"theta",th,"n_eff",n,sprintf("%s %.2f",rownames(R),rowMeans(R)),"\n")}
for(nm in c("lf_n","wf_n")){v<-local({load("data/opal_baseline_data.rda");opal_baseline_data[[nm]]});cat("opal_baseline",nm,": share of samples rounding to 0:",round(mean(floor(v+.5)==0),3),"\n")}
load("data/io_yft_data.rda");cat("io_yft lf_n: median",median(io_yft_data$lf_n),"share to 0:",mean(floor(io_yft_data$lf_n+.5)==0),"\n")
# priors on shared values
for(m in c("io_yft","opal_baseline")){q<-new.env();for(s in c("map","parameters","data"))load(sprintf("data/%s_%s.rda",m,s),q);mp<-q[[paste0(m,"_map")]]
 for(n in names(mp)){t<-table(mp[[n]]);if(any(t>1))cat(m,n,"shared levels",sum(t>1),"elements per level",paste(t[t>1],collapse=","),"\n")}}
})
