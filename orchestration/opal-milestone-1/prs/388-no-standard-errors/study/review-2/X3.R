source("/tmp/w/pre5.R")
cat("--- random effects, only fixed parameter held: literal advice\n"); r<-q(opal_fit(q(opal_build(small_opal_object(random=TRUE))),check=FALSE)); p<-r$fit$opt$par; print(p); b<-r$bounds; str(b)
hold<-function(r,delta=.5){b<-r$bounds; b$upper[1]<-r$fit$opt$par[[1]]-delta; pa<-r$fit$parameters; pa[[names(r$fit$opt$par)[1]]][1]<-b$upper[[1]]-.1; q(opal_fit(q(opal_build(opal_update(r,parameters=pa,bounds=b))),check=FALSE))}
fit<-hold(r); z<-no_se_message(opal_estimates(fit),"opal_estimates_at_bound"); cat(z$text,"\n")
if(!is.null(z$text)){ map<-fit$map; map[[names(p)[1]]]<-factor(NA); u<-tryCatch(q(opal_build(opal_update(fit,parameters=fit$fit$parameters,map=map,bounds=no_se_bounds(z$text,fit)))),error=function(e){cat("BUILD ERROR",conditionMessage(e),"\n");NULL}); if(!is.null(u)){f<-tryCatch(q(opal_fit(u,check=FALSE)),error=function(e){cat("FIT ERROR",class(e)[1],conditionMessage(e),"\n");NULL}); if(!is.null(f)) say("refit",opal_estimates(f))}}
cat("--- scalar bounds\n"); g<-no_se_good(); u<-tryCatch(q(opal_build(opal_update(g,parameters=g$fit$parameters,bounds=list(lower=-Inf,upper=-0.05)))),error=function(e){cat("ERR",conditionMessage(e),"\n");NULL}); if(!is.null(u)) str(u$bounds)
cat("--- given report whose full Hessian is not PD, free block PD\n")
