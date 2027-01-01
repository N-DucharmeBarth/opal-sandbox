# args: first seed, sets, scenario, out, exact (1/0)
source("common.R"); source("draw.R"); a<-commandArgs(TRUE); s0<-as.integer(a[1]); ns<-as.integer(a[2]); sc<-a[3]; out<-a[4]; do<-a[5]=="1"
make<-function(dist){ cfg<-engine_config(data=engine_data(years=2001:2012,fleets="a")); cfg$settings<-.opal_place_setting(cfg$settings,"catchability_unit","uncentred"); k<-cfg$likelihood$component=="length_composition"; cfg$likelihood$distribution[k]<-dist; cfg$likelihood$n_cap[k]<-20
 P<-cfg$parameters; P$random[P$parameter=="recruitment_deviation"]<-TRUE; P$init[P$parameter=="sigma_r"]<-0.6; P$init[P$parameter=="B0"]<-1500; q<-P$parameter=="catchability"; P$init[q]<-1/1000; P$lower[q]<-1e-9; P$prior[q]<-"none"; P$init[P$parameter=="recruitment_bias_adjustment"]<-1; cfg$parameters<-P; cfg}
cfg<-make("multinomial"); qt<-function(x) suppressWarnings(suppressMessages(x)); e<-qt(opal_setup(cfg,engine="event_walk"))$engine_inputs; p<-e$parameters; es<-e; ps<-p
if(sc=="index_sd") es$index_records$sd_log<-2*es$index_records$sd_log
if(sc=="sigma_r") ps$log_sigma_r<-log(1.2)
if(sc=="overdispersed"){ es<-qt(opal_setup(make("dirichlet_multinomial"),engine="event_walk"))$engine_inputs; ps<-es$parameters; ps$log_lf_tau[]<-log(20) }
ob<-.opal_engine_object(es,.opal_engine_objective,ps,silent=TRUE)
one<-function(seed){ set.seed(seed); s<-ob$simulate(ob$env$last.par); d<-e; d$index_obs<-as.numeric(s$index_obs); d$comp_obs<-as.numeric(s$comp_obs); if(sc=="q_trend") d$index_obs<-d$index_obs+0.06*seq_along(d$index_obs)
 r<-d$composition_records; con<-.opal_composition_constants(lapply(seq_len(nrow(r)),function(i) d$comp_obs[r$obs_start[i]:r$obs_end[i]]),r$n,rep(FALSE,nrow(r))); d$composition_records$cells<-con$cells; d$composition_records$log_norm<-con$log_norm
 st<-function(I,C){ z<-I$residual; z<-z[is.finite(z)]; w<-C$residual[is.finite(C$residual)]; t<-seq_along(z); c(ni=length(z),si=sum(z^2),ar=if(length(z)>2) cor(z[-1],z[-length(z)]) else NA,tr=sum((t-mean(t))*z)/sqrt(sum((t-mean(t))^2)),nc=length(w),sc=sum(w^2),mc=sum(w)/sqrt(length(w)))}
 L<-draw_residuals(d,p,cfg$data$indices); g<-draw_residuals(d,p,cfg$data$indices,m=200); m<-d; m$random<-character(); D<-draw_effects(d,p,200); ob1<-.opal_engine_object(d,.opal_engine_objective,p,silent=TRUE); ob1$fn(ob1$par); hat<-ob1$env$parList(par=ob1$env$last.par); u<-(g$parameters$rdev_est)/0.6
 res<-list(laplace=c(st(L$index,L$composition),su=sum((L$parameters$rdev_est/.6)^2)),draw=c(st(g$index,g$composition),su=sum(u^2)),mode=c(st(.opal_index_residuals(m,hat,cfg$data$indices),qt(.opal_engine_composition_residuals(m,NULL,hat))),su=sum((hat$rdev_est/.6)^2)))
 if(do) res$exact<-c(st(.opal_index_residuals(d,p,cfg$data$indices),qt(.opal_engine_composition_residuals(d,.opal_engine_objective,p))),su=NA)
 data.frame(seed=seed,scenario=sc,how=names(res),do.call(rbind,res),nu=length(u),ess=ess(D$lw))}
all<-NULL;t0<-proc.time()[3]; for(s in s0+seq_len(ns)){ all<-rbind(all,tryCatch(one(s),error=function(e){cat("ERR",s,conditionMessage(e),"\n");NULL})); if((s-s0)%%10==0){saveRDS(all,out);cat(s-s0,round(proc.time()[3]-t0),"\n");flush(stdout())}}; saveRDS(all,out)
