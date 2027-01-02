suppressMessages(devtools::load_all("opal",quiet=TRUE)); for(f in list.files("opal/tests/testthat","^helper",full.names=TRUE)) source(f)
z<-readRDS("inventory.rds"); d<-z$d; k<-1
fit0<-s301_attach(s301_config(estimate=c("B0","catchability"))); mc<-mcmc_attach(s301_object(mcmc_config())); lf<-s301_attach(engine_config()); rf<-s301_attach(s301_random(engine_config()))
ns<-asNamespace("opal"); log<-list(); cur<-""
f<-ns$.opal_data_of; w<-f; body(w)<-bquote({ if(.opal_is_v7(x)) .(function(){ st<-vapply(sys.calls(),function(c) substr(deparse(c[[1]])[1],1,50),""); st<-grep("^[.]?opal|^plot|^get_|init_from",st,value=TRUE); log[[length(log)+1L]]<<-c(cur,paste(setdiff(tail(st,5),".opal_data_of"),collapse=" > "))})(); .(body(f))}); unlockBinding(".opal_data_of",ns); assign(".opal_data_of",w,ns)
run<-function(name,e){cur<<-name; r<-tryCatch({suppressWarnings(suppressMessages(force(e)));"ok"},error=function(err) substr(conditionMessage(err),1,150)); if(r!="ok") cat("ERR",name,r,"\n")}
q<-function(f,x,...) {nm<-f; run(nm,utils::capture.output(print(getExportedValue("opal",f)(x,...))))}
for(f in c("opal_build","opal_rtmb","validate_opal_obj","opal_check","opal_diagnose","opal_report","opal_estimates","opal_data_weights","opal_catchability","opal_phase_records","opal_multistart_","opal_msy","opal_osa","plot_biomass_spawning","plot_catch","plot_cpue","plot_hrate","plot_initial_numbers","plot_natural_mortality","plot_recruitment","plot_composition","plot_mean_size")) if(f%in%z$ex) q(f,lf)
q("opal_posterior",mc); q("plot_prior_posterior",mc); q("opal_osa",rf); q("opal_compare",lf); run("opal_compare2",opal_compare(a=lf,b=rf)); run("summary",print(summary(lf))); run("print",print(lf)); run("update",opal_update(lf,control=list())); run("init_from",init_from(engine_config(),lf))
run("fit",opal_fit(s301_object(engine_config()))); run("profile",opal_profile(fit0,"cpue:catchability",1)); run("grid",opal_grid(s301_object(s301_config()),list(a=s301_config()))); run("jitter",opal_multistart(fit0,opal_jitter(fit0,1,seed=1)))
run("save",{f<-tempfile(fileext=".rds");opal_save(lf,f);opal_read(f)}); run("sdr",opal_mcmc(fit0,cores=1,chains=1,num_samples=20,num_warmup=20,check=FALSE,seed=1))
for(g in grep("^get_",getNamespaceExports("opal"),value=TRUE)) if(length(formals(getExportedValue("opal",g)))&&names(formals(getExportedValue("opal",g)))[1]=="x") q(g,lf)
cfg<-engine_config(); cfg$parameters$estimate[cfg$parameters$parameter=="sigma_r"]<-TRUE; run("fit_sigma_r",opal_fit(s301_object(cfg)))
cfg2<-s301_random(engine_config()); run("fit_random",opal_fit(s301_object(cfg2)))
if(!length(log)) cat("no read of data on a new object\n")
m<-unique(do.call(rbind,log)); cat("entered on new objects:\n"); s<-split(m[,1],m[,2]); for(n in names(s)) cat(n,":",length(s[[n]]),paste(head(s[[n]],6),collapse=" "),"\n"); cat(length(k),"flagged\n")
