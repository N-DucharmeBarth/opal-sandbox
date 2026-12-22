# What rounding to integer counts does to composition samples at their input n
# (before var_adjust) and at the n the stored fits used. Run from an opal checkout;
# argument 1: the sandbox checkout (stored fits).
sandbox <- commandArgs(TRUE)[1]
int <- local({e<-new.env();sys.source("R/prep-lf.R",e);e$.opal_integerize_composition})
sdw <- function(v) {b<-seq_along(v); m<-sum(b*v)/sum(v); sqrt(sum((b-m)^2*v)/sum(v))}
row <- function(src, L) {                     # L: list of count vectors, each summing to n
  L <- L[vapply(L,sum,0)>0]; n <- vapply(L,sum,0)
  z <- floor(n+.5)==0
  r <- vapply(L[!z],function(v){y<-int(v,sum(v))$counts;c(sdw(y)/sdw(v),sum(v[y==0])/sum(v))},numeric(2))
  data.frame(source=src,samples=length(n),bins=max(lengths(L)),n_median=signif(median(n),3),
    dropped_pct=round(100*mean(z),1),n_below_20_pct=round(100*mean(n<20),1),n_below_50_pct=round(100*mean(n<50),1),
    sd_ratio_median=round(median(r[1,],na.rm=TRUE),2),fish_in_emptied_bins_pct=round(100*median(r[2,]),1))}
long <- function(src,x,keys,val,bin){x<-as.data.frame(x);x<-x[order(x[[bin]]),];row(src,split(as.numeric(x[[val]]),do.call(paste,x[keys])))}
for(f in c("io_yft_obs","opaka_lf","wcpo_bet_lf","wcpo_bet_wf")) load(paste0("data/",f,".rda"))
k<-c("ts","fishery")
A<-rbind(long("io_yft_obs",io_yft_obs$compositions,c("fleet","type","year","month","season","sex"),"count","bin_lower"),
 long("opaka_lf",opaka_lf,k,"value","bin"),long("wcpo_bet_lf",wcpo_bet_lf,k,"value","bin"),long("wcpo_bet_wf",wcpo_bet_wf,k,"value","bin"))
fit<-function(cs,file,get){d<-get(readRDS(file.path(sandbox,"case-studies",cs,"vignettes/data",file)))
 nb<-if(length(d$lf_nbins_i))d$lf_nbins_i else rep(length(d$lf_obs_flat)/length(d$lf_n),length(d$lf_n))
 stopifnot(sum(nb)==length(d$lf_obs_flat))
 ord<-if(length(d$lf_nbins_i)) rep(seq_along(nb),nb) else rep(seq_along(nb),each=nb[1])
 L<-unname(split(d$lf_obs_flat,ord)); n<-vapply(L,sum,0); stopifnot(isTRUE(all.equal(sort(n),sort(as.numeric(d$lf_n)),tolerance=1e-6)))
 fy<-rep(d$lf_fishery_f,d$lf_n_f); va<-rep_len(d$lf_var_adjust,d$n_fishery)[fy]
 rbind(row(paste(cs,"input n"),Map(`*`,L,va)),row(paste(cs,"n as fitted"),L))}
o1<-function(x)x$O1$data
B<-rbind(fit("epo-bet","epo-bet-opal-fits.rds",o1),fit("npo-bsh","npo-bsh-opal-fits.rds",o1),fit("npo-swo","npo-swo-opal-fits.rds",o1),fit("swpo-alb","swpo-alb-opal-fits.rds",o1))
options(width=200); print(rbind(A,B),row.names=FALSE)
