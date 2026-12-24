suppressMessages(pkgload::load_all("op388", quiet=TRUE)); q <- opaka_quickstart_inputs(); qq<-function(e) suppressMessages(suppressWarnings(e))
o <- qq(opal_build(opal_obj(q$data,q$parameters,map=q$map)))
f <- function(it,ns=0L){ x<-qq(opal_fit(o,newton_steps=ns,control=if(is.null(it)) list() else list(iter.max=it,eval.max=2*it))); r<-opal_rtmb(x); p<-x$fit$opt$par; H<-as.matrix(.opal_fit_hessian(r,p)); g<-as.vector(r$gr(p)); ev<-min(eigen(H,symmetric=TRUE,only.values=TRUE)$values)
  se<-if(ev>0) sqrt(diag(solve(H))) else rep(NA,length(p)); d<-if(ev>0) abs(solve(H,g))/se else NA; list(p=p,se=se,row=data.frame(it=if(is.null(it))"default" else it,newton=ns,obj=round(x$fit$opt$objective,3),maxgrad=signif(max(abs(g)),2),passes=isTRUE(x$validation$fit$passes),pd=ev>0,dist=signif(max(d),2)))}
best<-f(NULL,5L); L<-c(list(best,f(NULL)),lapply(c(10,20,40,60,80,100,120),f))
print(do.call(rbind,lapply(L,function(z) cbind(z$row, se_ratio=if(z$row$pd) paste(signif(range(z$se/best$se),3),collapse="-") else "-"))))
