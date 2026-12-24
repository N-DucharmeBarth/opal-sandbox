source("/tmp/w/pre.R"); a<-commandArgs(TRUE); i<-opaka_inputs()
f<-list(good=no_se_good(),random=q(opal_fit(q(opal_build(small_opal_object(random=TRUE))),check=FALSE)),spec=q(opal_fit(q(opal_build(opal_obj(q(opal_setup(readRDS("/tmp/w/g/spec.rds")$cfg))))),check=FALSE,newton_steps=10L)),quick=q(opal_fit(q(opal_build(opal_obj(i$data,i$parameters,i$map))),check=FALSE,newton_steps=10L)))
saveRDS(lapply(f,function(x) {t<-system.time(e<-q(opal_estimates(x)))[3]; list(est=e$estimate,se=e$se,t=t,rand=e$effect=="random")}),a[1])
