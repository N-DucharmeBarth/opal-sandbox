# args: first seed, n sets, sigma_r, out
source("common.R"); a<-commandArgs(TRUE); s0<-as.integer(a[1]); ns<-as.integer(a[2]); sr<-as.numeric(a[3]); out<-a[4]
cfg<-engine_config(data=engine_data(years=2001:2008))
cfg$settings<-.opal_place_setting(cfg$settings,"catchability_unit","uncentred")
k<-cfg$likelihood$component=="length_composition"; cfg$likelihood$distribution[k]<-a[5]; cfg$likelihood$n_cap[k]<-20
P<-cfg$parameters; P$random[P$parameter=="recruitment_deviation"]<-TRUE; P$init[P$parameter=="sigma_r"]<-sr; P$init[P$parameter=="B0"]<-3000; P$init[P$parameter=="catchability"]<-1/2000; P$prior[P$parameter=="catchability"]<-"none"; P$lower[P$parameter=="catchability"]<-1e-9; cfg$parameters<-P
P<-cfg$parameters; i<-P$parameter=="recruitment_bias_adjustment"; cfg$parameters$init[i]<-1
e<-suppressWarnings(suppressMessages(opal_setup(cfg,engine="event_walk")))$engine_inputs; p<-e$parameters
if(any(grepl("theta|tau",names(p)))) p$log_lf_tau[]<-log(20)
one<-function(seed){ set.seed(seed); ob<-.opal_engine_object(e,.opal_engine_objective,p,silent=TRUE); s<-ob$simulate(ob$env$last.par); d<-e; d$index_obs<-as.numeric(s$index_obs); d$comp_obs<-as.numeric(s$comp_obs)
 r<-d$composition_records; con<-.opal_composition_constants(lapply(seq_len(nrow(r)),function(i) d$comp_obs[r$obs_start[i]:r$obs_end[i]]),r$n,r$distribution=="dirichlet"); d$composition_records$cells<-con$cells; d$composition_records$log_norm<-con$log_norm
 dq<-d; dq$random<-intersect(names(p),c("rdev_est","log_cpue_q")); 
 I<-.opal_index_residuals(dq,p,cfg$data$indices); I0<-.opal_index_residuals(d,p,cfg$data$indices); C<-suppressMessages(.opal_engine_composition_residuals(dq,.opal_engine_objective,p))
 rbind(data.frame(seed=seed,kind="index, q averaged",id=seq_len(nrow(I)),z=I$residual,reason=I$reason),data.frame(seed=seed,kind="index, q known",id=seq_len(nrow(I)),z=I0$residual,reason=I0$reason),data.frame(seed=seed,kind=e$composition_records$distribution[match(C$record,r$record)],id=C$record*100+C$bin,z=C$residual,reason=C$reason))}
if(ns==1) print(p[c("log_cpue_q","log_lf_tau","log_sigma_r")])
all<-NULL;t0<-proc.time()[3]; for(s in s0+seq_len(ns)){ r<-tryCatch(one(s),error=function(e){cat("ERR",s,conditionMessage(e),"\n");NULL}); all<-rbind(all,r); if((s-s0)%%5==0) saveRDS(all,out); if((s-s0)%%10==0){cat(s-s0,round(proc.time()[3]-t0),"\n");flush(stdout())}}
saveRDS(all,out); print(table(all$kind,all$reason)); print(do.call(rbind,tapply(all$z,all$kind,function(z){z<-z[is.finite(z)];c(n=length(z),mean=mean(z),sd=sd(z),beyond2=mean(abs(z)>1.96),p=ks.test(z,"pnorm")$p.value)}))); cat("s",proc.time()[3]-t0,"\n")
