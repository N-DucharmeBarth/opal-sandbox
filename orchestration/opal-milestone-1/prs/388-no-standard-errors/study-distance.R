suppressMessages(pkgload::load_all("op388", quiet=TRUE)); q <- opaka_quickstart_inputs(); qq<-function(e) suppressMessages(suppressWarnings(e))
o <- qq(opal_build(opal_obj(q$data,q$parameters,map=q$map)))
f <- function(it,ns=0L){ x<-qq(opal_fit(o,newton_steps=ns,check=FALSE,control=if(is.null(it)) list() else list(iter.max=it,eval.max=2*it))); r<-opal_rtmb(x); p<-x$fit$opt$par; H<-as.matrix(.opal_fit_hessian(r,p)); g<-as.vector(r$gr(p)); se<-sqrt(diag(solve(H))); list(p=p,se=se,d=solve(H,g))}
b<-f(NULL,5L); for(i in list(10,20,40,60,80,NULL)) {z<-f(i); cat(if(is.null(i))"default" else i, " predicted", signif(max(abs(z$d)/z$se),2), " true (se at the optimum)", signif(max(abs(z$p-b$p)/b$se),2),"\n")}
