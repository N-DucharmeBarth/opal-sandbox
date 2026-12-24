source("/tmp/w/pre.R"); real<-get(".opal_fit_hessian",ns); n<-0; unlockBinding(".opal_fit_hessian",ns); assign(".opal_fit_hessian",function(...){n<<-n+1;real(...)},ns)
for(k in commandArgs(TRUE)){fr<-strsplit(k,"+",fixed=TRUE)[[1]]; f<-q(opal_fit(no_se_obj(fr),check=FALSE,newton_steps=5L)); par<-f$fit$opt$par
for(j in 1:2){ if(j==2) f<-no_se_at(f,par+1e-3); s<-no_se_sdreport(f); ch<-q(opal_check(f)); pd<-ch$validation$fit$metrics$positive_hessian; nb<-nrow(ch$validation$fit$metrics$at_bounds)
cl<-function(x,...){m<-character();withCallingHandlers(suppressWarnings(e<-opal_estimates(x,...)),message=function(z){m<<-c(m,sub("opal_estimates_","",class(z)[1]));invokeRestart("muffleMessage")});sprintf("%d[%s]",sum(is.finite(e$se)),paste(m,collapse=","))}
n<-0;a<-cl(f);n1<-n;n<-0;b<-cl(f,sdreport=s);n2<-n;n<-0;c<-cl(ch);d<-cl(ch,sdreport=s)
cat("CASE",k,c("fit","shift")[j],"PD",pd,"nbound",nb,"| computed",a,"given",b,"checked",c,"checked+given",d,"| hessians",n1,n2,if(length(unique(c(a,b,c,d)))>1)"DIFFER","\n")}}
