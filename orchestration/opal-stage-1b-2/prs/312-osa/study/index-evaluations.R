# evaluations and time of exact index residuals, compositions held at their values
source("common.R"); m<-commandArgs(TRUE)[1]; say<-function(...){cat(m,...,"\n");flush(stdout())}
x<-mk(m,TRUE); if(m=="opakapaka"){x<-readRDS("fit-re-opakapaka.rds"); p<-x$fit$parameters}else{x0<-readRDS(paste0(S,"fit-",m,".rds")); o<-opal_rtmb(x0); p<-o$env$parList(o$env$last.par.best)}
inp<-.opal_object_inputs(x); nf<-0L
q <- deparse(TMB::tmbprofile); j <- grep("y <- try(f.original(x)", q, fixed = TRUE); stopifnot(length(j)==1); q[j] <- paste(".GlobalEnv$nf <- .GlobalEnv$nf + 1L;", q[j]); tp <- eval(parse(text = q)); environment(tp) <- asNamespace("TMB")
g<-RTMB:::oneStepPredict_patch; ge<-new.env(parent=environment(g)); ge$tmbprofile<-tp; environment(g)<-ge; assignInNamespace("oneStepPredict_patch",g,"RTMB")
invisible(.opal_walks_readable()); tm<-function(e) system.time(e,gcFirst=FALSE)[[3]]
.opal_with_tape_settings({ob<-.opal_engine_object(inp,.opal_engine_objective,p,silent=TRUE); w<-.opal_engine(p,inp); r<-inp$index_records; sd<-.opal_index_expected(w$vulnerable,p,inp,w$vulnerable_unfished)$sd; ob$env$obs$index_obs<-ob$env$obs$index_obs+.opal_index_shift
for(j in round(seq(.15,.9,length.out=4)*nrow(r))) for(by in c(2,4)){ nf<-0L; s<-tm(z<-.opal_predict(ob,"index_obs",r$obs[j],seq_len(r$obs[j]-1L),discrete=FALSE,seed=NULL,adaptive=FALSE,h=sd[j]/by,ytol=10,maxit=10000)); say("value",j,"steps SD /",by,"evaluations",nf,"s with taping",round(s,1),"residual",round(.opal_tail_residual(as.matrix(z[1:3]),.5),3),z$reason)}})
