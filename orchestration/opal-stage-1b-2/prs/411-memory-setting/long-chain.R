a<-commandArgs(TRUE); save<-a[1]=="on"; seed<-as.integer(a[2]); it<-as.integer(a[3]); depth<-as.integer(a[4])
.libPaths(c("/tmp/claude-0/s/512337762478/scratchpad/lib411",.libPaths())); suppressMessages(library(opal)); options(opal.save_memory=save)
Sys.setenv(OPAL_BENCHMARK_ROOT="/home/user/opal"); source("/home/user/opal/tests/testthat/helper-benchmark.R"); q<-function(x) suppressMessages(suppressWarnings(x))
# without bounds: with them the chains start far from the fit (#406)
cfg<-benchmark_walk_object("opaka_random_walk")$config; cfg$parameters$lower<-ifelse(cfg$parameters$lower<0,-Inf,0); cfg$parameters$upper<-Inf
x<-q(opal_build(q(opal_obj(q(opal_setup(cfg,engine="event_walk")))))); opal_clear_cache()
p<-readRDS("/tmp/claude-0/s/512337762478/scratchpad/cv-base/fit-event_walk.rds")$fit$opt
f<-q(opal_attach_fit(x,list(par=p$par,objective=p$objective,convergence=0L),check=FALSE)); opal_clear_cache(); gc()
# time of the tapings, and the count of calls of the sampler's functions
n<-c(fn=0,gr=0); old<-getFromNamespace(".opal_compressed","opal")
t<-system.time(utils::capture.output(m<-q(opal_mcmc(f,laplace=TRUE,metric="unit",seed=seed,chains=1,cores=1,num_warmup=it/2,num_samples=it/2,check=FALSE,control=list(max_treedepth=depth)))))[[3]]
s<-m$mcmc; lf<-tryCatch(sum(s$sampler_params[[1]][,"n_leapfrog__"]),error=function(e) NA)
cat("CHAIN",a,"seconds",round(t),"iterations",it,"leapfrogs",lf,"dim",dim(s$samples),"peak MB",round(benchmark_hwm()/1e6),"mean log_B0",signif(mean(s$samples[,1,"log_B0"]),8),"\n"); if(is.na(lf)) print(names(s))
