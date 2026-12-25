T<-"/tmp/opaka-support/"; suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE))
x <- readRDS("/tmp/opaka-support/opaka.rds"); e<-x$e; p<-x$p; D<-readRDS("/tmp/opaka-support/opaD.rds")
src <- deparse(RTMB:::oneStepPredict_patch); env <- environment(RTMB:::oneStepPredict_patch)
i <- grep("newobj$fn(observation(k, y))", src, fixed = TRUE); src[i] <- sub("newobj$fn(observation(k, y))", "{.GlobalEnv$n_f <- .GlobalEnv$n_f + 1L; .t<-proc.time()[3]; .v<-newobj$fn(observation(k, y)); .GlobalEnv$t_f<-.GlobalEnv$t_f+proc.time()[3]-.t; .v}", src[i], fixed = TRUE)
q <- deparse(TMB::tmbprofile); j <- grep("y <- try(f.original(x)", q, fixed = TRUE); q[j] <- paste(".GlobalEnv$n_w <- .GlobalEnv$n_w + 1L;", q[j])
tp <- eval(parse(text = q)); environment(tp) <- asNamespace("TMB"); assignInNamespace("tmbprofile", tp, "TMB")
g <- eval(parse(text = src)); e2 <- new.env(parent = env); e2$tmbprofile <- tp; environment(g) <- e2; assignInNamespace("oneStepPredict_patch", g, "RTMB")
nt<-TMB::newton; b0<-body(nt); body(nt)<-as.call(append(as.list(b0),expression({he_0<-he; he<-function(...) {.GlobalEnv$n_i<-.GlobalEnv$n_i+1L; he_0(...)}}),1)); environment(nt)<-asNamespace("TMB"); n_i<-0L; assignInNamespace("newton",nt,"TMB")
o<-.opal_engine_object(e,.opal_engine_objective,p,silent=TRUE); o$fn(); big<-max(e$composition_records$n); cat("newton counter",n_i,"\n")
x<-readRDS(paste0(T,"opag.rds")); w<-x$w; g<-x$g
ask<-function(cells,...){n_f<<-n_w<<-n_i<<-0L; t_f<<-0; s<-system.time(z<-RTMB::oneStepPredict(o,observation.name="comp_obs",method="oneStepGeneric",discrete=TRUE,subset=cells,conditional=seq_len(cells[1]-1L),seed=1L,trace=FALSE,...))[3]; list(z=z,c(s=round(unname(s),1),evals=n_f+n_w,steps=n_i))}
first<-vapply(g,`[`,1,1); for(start in c(330,1,381,667,759,970,51)) { k<-g[[which(first==start)]]; cells<-D$cell[k]; lo<-min(w[k,1]); hi<-max(w[k,2])
 a<-ask(cells,range=c(0,big+1),adaptive=FALSE,ytol=25,maxit=big+1); tot<-a[[2]]
 far<-which(a$z$nll-pmin(a$z$nlcdf.lower,a$z$nlcdf.upper)>25); for(m in far){l<-ask(cells[m],range=c(0,big+1),adaptive=FALSE,ytol=650,maxit=big+1); tot<-tot+l[[2]]; a$z[m,names(l$z)]<-l$z}
 b<-ask(cells,discreteSupport=lo:hi); r<-ask(cells,discreteSupport=lo:hi,reverse=TRUE); en<-ask(cells,discreteSupport=c(lo,hi))
 pr<-function(l,v) cat(sprintf("%-10s s %6.1f evals %4d newton steps %5d\n",l,v[1],v[2],v[3]))
 cat("residuals",start,"n",length(k),"support",lo,hi,"observed",D$obs[k],"far",length(far),"\n"); pr("walk",tot);pr("support",b[[2]]);pr("reversed",r[[2]]);pr("ends",en[[2]]); cat("largest difference in Fx",max(abs(a$z$Fx-b$z$Fx)),max(abs(a$z$Fx-r$z$Fx)),"load",strsplit(readLines("/proc/loadavg")," ")[[1]][1],"\n") }
