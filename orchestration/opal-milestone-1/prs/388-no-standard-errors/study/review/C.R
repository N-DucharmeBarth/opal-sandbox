source("/tmp/w/pre.R")
# advice followed literally, configured model
cfg<-spec348_config(); pt<-cfg$parameters; print(unique(pt[pt$estimate%in%TRUE,c("quantity","parameter")])); cat("fleets",cfg$data$fleets$fleet,"\n")
x<-q(opal_build(opal_obj(q(opal_setup(cfg))))); f<-q(opal_fit(x,check=FALSE,newton_steps=10L)); cat("grad",max(abs(opal_rtmb(f)$gr(f$fit$opt$par))),"\n")
e<-say("base",opal_estimates(f)); e<-e[!grepl("rdev",e$engine_name),]; print(e[,c("label","parameter","version","slot","index","estimate","se","unit","engine_name")])
saveRDS(list(cfg=cfg,f=f,e=e),"/tmp/w/g/spec.rds")
