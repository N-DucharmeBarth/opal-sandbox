# do two chains of 75 after 75 settle, how long do they take, and is the index SDNR over draws right (0.32 by weights)?
source("common.R"); m<-commandArgs(TRUE)[1]; x<-mk(m,TRUE); if(m=="opakapaka"){x<-readRDS("fit-re-opakapaka.rds"); p<-x$fit$parameters}else{x0<-readRDS(paste0(S,"fit-",m,".rds")); o<-opal_rtmb(x0); p<-o$env$parList(o$env$last.par.best)}
inp<-.opal_object_inputs(x); t0<-proc.time()[3]; g<-.opal_draw_target(inp,p,.opal_engine_objective); t1<-proc.time()[3]; cat(m,"mode, Hessian, tape s",t1-t0,"\n"); i2<-inp; i2$random<-character(); z<-NULL
for(s in seq_len(if(m=="opakapaka") 5 else 1)){ t1<-proc.time()[3]; q<-.opal_draw_chains(g,75L,s); cat("chains s",proc.time()[3]-t1,"rhat",q$rhat,"ess",q$ess,q$settled,"\n"); for(k in seq(85,150,by=5)) for(ch in 1:2) z<-c(z,sd(.opal_index_residuals(i2,g$parameters(unname(q$samples[k,ch,seq_along(g$object$par)])),x$config$data$indices)$residual))}
cat("index SDNR over draws: mean",mean(z),"sd",sd(z),"n",length(z),"\n")
