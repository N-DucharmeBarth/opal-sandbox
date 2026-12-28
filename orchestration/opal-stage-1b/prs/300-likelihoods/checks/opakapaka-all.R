S<-"/tmp/claude-0/s/841962439794/scratchpad/"; suppressMessages(devtools::load_all("/tmp/claude-0/s/841962439794/scratchpad/opal-5ec2c350",quiet=TRUE))
x<-readRDS(paste0(S,"opaka.rds")); e<-x$e; p<-x$p
data<-suppressMessages(.opal_residual_data(e$composition_records,e$comp_obs)); e$composition_records<-data$records; e$comp_obs<-data$comp_obs
o<-.opal_residual_object(e,.opal_engine_objective,p); t<-data$table; k<-which(t$drawn); cells<-t$cell[k]; big<-max(data$records$n); cat("residuals",length(k),"largest",big,"\n")
nf<-0L
count<-function(expr){nf<<-0L; s<-system.time(v<-force(expr),gcFirst=FALSE)[3]; list(v=v,s=s,n=nf)}
q <- deparse(TMB::tmbprofile); j <- grep("y <- try(f.original(x)", q, fixed = TRUE); q[j] <- paste(".GlobalEnv$nf <- .GlobalEnv$nf + 1L;", q[j]); tp <- eval(parse(text = q)); environment(tp) <- asNamespace("TMB"); assignInNamespace("tmbprofile", tp, "TMB")
g<-RTMB:::oneStepPredict_patch; ge<-new.env(parent=environment(g)); ge$tmbprofile<-tp; environment(g)<-ge; assignInNamespace("oneStepPredict_patch",g,"RTMB")
invisible(.opal_walks_readable())
n<-as.integer(commandArgs(TRUE)[1])
w<-commandArgs(TRUE)[1]; blocks<-eval(parse(text=commandArgs(TRUE)[2]))
size<-50L
for(b in blocks){ i<-seq((b-1L)*size+1L,min(b*size,length(cells))); sub<-cells[i]; f<-paste0(S,"opaka-block-",w,"-",b,".rds"); if(file.exists(f)) next
 stopifnot(setdiff(seq_len(max(sub)),cells[seq_len(max(i))]) |> length() >= 0)
 a<-list(discrete=TRUE,seed=1L,range=c(0,big+1),adaptive=FALSE,ytol=25,maxit=big+1); con<-seq_len(sub[1]-1L)
 r<-if(w=="plain") count(suppressWarnings(do.call(RTMB::oneStepPredict,c(list(o,observation.name="comp_obs",method="oneStepGeneric",subset=sub,conditional=con,trace=FALSE),a)))) else count(do.call(.opal_predict,c(list(o,"comp_obs",sub,con),a)))
 cat(w,"block",b,"n",length(sub),"seconds",r$s,"evaluations",r$n,if(w!="plain") paste("failed",sum(r$v$reason!=""),"short",sum(r$v$short)),"\n"); saveRDS(r,f)}
