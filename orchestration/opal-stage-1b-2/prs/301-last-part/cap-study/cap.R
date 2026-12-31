v<-commandArgs(TRUE)[1]; .libPaths(c(paste0("cap/",v,"/lib"),.libPaths())); suppressMessages(library(opal)); Sys.setenv(OPAL_BENCHMARK_ROOT="/home/user/opal"); source("/home/user/opal/tests/testthat/helper-benchmark.R")
info<-function(p) .Call(get("InfoADFunObject",asNamespace("RTMB")),p$ptr)$opstack_size
q<-function(x) suppressMessages(suppressWarnings(x))
one<-function(name,x){ i<-x[["engine_inputs"]]; r<-table(table(i$removals$event)); b<-system.time(o<-q(opal_rtmb(x,fresh=TRUE)))[[3]]; p<-o$par; o$fn(p); o$gr(p); rnd<-length(o$env$random)>0
 n<-if(rnd) 20 else if(length(p)>200) 150 else 1500; t<-sapply(1:3,function(k) c(system.time(for(j in 1:n) o$fn(p+j*1e-10))[[3]],system.time(for(j in 1:n) o$gr(p+j*1e-10))[[3]])/n*1e3)
 cat(v,name,"| events by fleets",paste(names(r),r,sep=":",collapse=" "),"| ops",info(o$env$ADFun),if(rnd) info(o$env$ADGrad) else NA,"| build",b,"| fn",round(median(t[1,]),3),"gr",round(median(t[2,]),3),"ms | value",sprintf("%.17g",as.numeric(o$fn(p))),"gr1",sprintf("%.17g",sum(o$gr(p))),"\n")}
one("opaka",benchmark_walk_object("opaka_walk")); one("opaka_random",benchmark_walk_object("opaka_random_walk")); one("io_yft",benchmark_walk_object("io_yft_walk"))
i<-benchmark_r_side_inputs("io_yft_setup"); cfg<-q(opal_config(i$obs,dt=.25,catch_method="harvest_rate",biology=benchmark_io_yft_biology())); one("io_yft_default",q(opal_obj(opal_setup(cfg,engine="event_walk"))))
