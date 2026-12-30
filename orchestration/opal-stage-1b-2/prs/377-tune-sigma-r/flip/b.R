suppressMessages(library(opal,lib.loc="/opt/lib377")); q<-function(e)suppressWarnings(suppressMessages(e)); ns<-asNamespace("opal"); b<-as.numeric(commandArgs(TRUE)); s<-readRDS("s.rds")
s$v$bias_adj_y[202]<-b; x<-q(do.call(ns$.opal_bias_refit,c(list(s$x,s$v),s$args))); r<-opal_report(x); saveRDS(list(x=x,r=r),paste0("full",b,".rds"))
new<-ns$.opal_bias_vectors(ns$.opal_bias_compute(x,"x",s$est,strict=FALSE),x,"values",s$est)$bias_adj_y[202]
sb<-r$spawning_biomass_y; k<-length(sb); dv<-x$fit$parameters$rdev_y; g<-max(abs(opal_rtmb(x)$gr(x$fit$opt$par)))
cat(sprintf("b %.3f asks %.4f grad %.1e B0 %.3f SB_end %.3f dep %.6f R202 %s rdev202 %.4f\n",b,new,g,r$B0,sb[k],sb[k]/sb[1],paste(signif(0,6),collapse=" "),dv[202]))
saveRDS(list(b=b,B0=r$B0,sb=sb,names=names(r)),paste0("b",b,".rds"))
