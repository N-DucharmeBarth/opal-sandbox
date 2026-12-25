S<-"/tmp/claude-0/s/841962439794/scratchpad/"; suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE))
x<-readRDS(paste0(S,"opaka.rds")); e<-x$e; p<-x$p
data<-suppressMessages(.opal_residual_data(e$composition_records,e$comp_obs)); e$composition_records<-data$records; e$comp_obs<-data$comp_obs
o<-.opal_residual_object(e,.opal_engine_objective,p); t<-data$table; k<-which(t$drawn); cells<-t$cell[k]; big<-max(data$records$n); cat("residuals",length(k),"largest",big,"\n")
nf<-0L
count<-function(expr){nf<<-0L; s<-system.time(v<-force(expr),gcFirst=FALSE)[3]; list(v=v,s=s,n=nf)}
q <- deparse(TMB::tmbprofile); j <- grep("y <- try(f.original(x)", q, fixed = TRUE); q[j] <- paste(".GlobalEnv$nf <- .GlobalEnv$nf + 1L;", q[j]); tp <- eval(parse(text = q)); environment(tp) <- asNamespace("TMB"); assignInNamespace("tmbprofile", tp, "TMB")
g<-RTMB:::oneStepPredict_patch; ge<-new.env(parent=environment(g)); ge$tmbprofile<-tp; environment(g)<-ge; assignInNamespace("oneStepPredict_patch",g,"RTMB")
invisible(.opal_walks_readable())
n<-as.integer(commandArgs(TRUE)[1])
run<-function(sub,tag,...){
 arg<-list(...)
 plain<-function() do.call(RTMB::oneStepPredict,c(list(o,observation.name=tag,method="oneStepGeneric",subset=sub,trace=FALSE),arg))
 lines<-NULL
 a<-count(suppressWarnings(plain())); b<-count(do.call(.opal_predict,c(list(o,tag,sub),arg))); 
 out<-utils::capture.output(suppressWarnings(do.call(RTMB::oneStepPredict,c(list(o,observation.name=tag,method="oneStepGeneric",subset=sub,trace=TRUE,tra=2),arg))))
 dis<-isTRUE(arg$discrete); w<-a$v
 ref<-cbind(if(dis) log(pmax(exp(w$nll-w$nlcdf.lower)-1,0)) else w$nll-w$nlcdf.lower, w$nll-w$nlcdf.upper)
 cat(tag,"n",length(sub),"identical",identical(unname(ref),unname(as.matrix(b$v[c("below","above")]))),"failed",sum(b$v$reason!=""),"short",sum(b$v$short),"| walk evaluations without",a$n,"with",b$n,"| s without",a$s,"with",b$s,"| printed lines",length(out),"bytes",sum(nchar(out)+1),"\n")
 r<-system.time(for(i in 1:20) .opal_read_walks(out,length(sub)),gcFirst=FALSE)[3]/20; cat("reading",r,"s\n")}
run(cells[seq_len(n)],"comp_obs",discrete=TRUE,seed=1L,range=c(0,big+1),adaptive=FALSE,ytol=25,maxit=big+1)
o$env$obs$index_obs<-o$env$obs$index_obs+100
m<-min(as.integer(commandArgs(TRUE)[2]),length(e$index_obs)); cat("index values",length(e$index_obs),"\n")
run(seq_len(m),"index_obs",discrete=FALSE,seed=NULL)
