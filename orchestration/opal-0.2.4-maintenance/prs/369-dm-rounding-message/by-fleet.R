# DO NOT USE THE FIGURES of this script (#369). It reads lf_obs_flat of stored fits
# with `addtocomp` still in it, so bins without fish count as holding fish and the
# share lost is overstated (NP swordfish: 9% to 58% here, 7% to 57% without it).
# The figures to use are in notes.md (package preparation, addtocomp removed).
int <- local({e<-new.env();sys.source("R/prep-lf.R",e);e$.opal_integerize_composition})
row <- function(src,L){n<-vapply(L,sum,0);L<-L[n>0];n<-n[n>0];z<-floor(n+.5)==0
 l<-vapply(L[!z],function(v){y<-int(v,sum(v))$counts;sum(v[y==0])/sum(v)},0)
 data.frame(src=src,samples=length(n),n_med=signif(median(n),4),n_min=signif(min(n),3),left_out=sum(z),lost_pct=round(100*median(l),2),whole=all(vapply(L,function(v)all(abs(v-round(v))<1e-8),NA)))}
by <- function(src,x,fl,keys,val){x<-as.data.frame(x);do.call(rbind,lapply(split(x,x[[fl]],drop=TRUE),function(d)row(paste(src,d[[fl]][1]),split(as.numeric(d[[val]]),do.call(paste,d[keys]),drop=TRUE))))}
for(f in c("io_yft_obs","opaka_lf","wcpo_bet_lf","wcpo_bet_wf")) load(paste0("data/",f,".rda"))
fit<-function(cs,file){d<-readRDS(file.path("/home/user/opal-sandbox/case-studies",cs,"vignettes/data",file))$O1$data
 nb<-if(length(d$lf_nbins_i))d$lf_nbins_i else rep(length(d$lf_obs_flat)/length(d$lf_n),length(d$lf_n))
 L<-unname(split(d$lf_obs_flat,rep(seq_along(nb),nb)));fy<-rep(d$lf_fishery_f,d$lf_n_f);va<-rep_len(d$lf_var_adjust,d$n_fishery)[fy]
 L<-Map(`*`,L,va);do.call(rbind,lapply(split(L,fy),function(z)row(cs,z)))|>transform(src=paste(cs,sort(unique(fy))))}
k<-c("ts","fishery")
o<-rbind(by("io_yft_obs",io_yft_obs$compositions,"fleet",c("type","year","month","season","sex"),"count"),
by("opaka_lf",opaka_lf,"fishery","ts","value"),by("wcpo_bet_lf",wcpo_bet_lf,"fishery","ts","value"),by("wcpo_bet_wf",wcpo_bet_wf,"fishery","ts","value"),
fit("npo-swo","npo-swo-opal-fits.rds"),fit("epo-bet","epo-bet-opal-fits.rds"),fit("npo-bsh","npo-bsh-opal-fits.rds"),fit("swpo-alb","swpo-alb-opal-fits.rds"))
o$flag<-ifelse(o$left_out>0|o$lost_pct>5,"FLAG","");options(width=160);print(o,row.names=FALSE)
