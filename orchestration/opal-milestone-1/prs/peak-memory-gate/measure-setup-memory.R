a<-commandArgs(TRUE); S<-a[1]; v<-a[2]; pad<-as.numeric(a[3])
root<-file.path(S,"head"); source(file.path(root,"tests/testthat/helper-benchmark.R")); Sys.setenv(OPAL_BENCHMARK_ROOT=root)
benchmark_load(file.path(S,if(v=="base")"lb" else "lh")); invisible(gc()); idle<-benchmark_hwm()
if(pad>0){x<-lapply(seq_len(pad*1000),function(i)numeric(100)+i)}  # small live objects shift the collections
run<-benchmark_operation("io_yft_setup"); g0<-gc(reset=TRUE)
t<-system.time(r<-run())[[3]]; g<-gc()
cat(v,pad,Sys.getenv("R_GC_MEM_GROW"),round((benchmark_hwm()-idle)/2^20),round(sum(g0[,2])),round(sum(g[,6])),round(sum(g[,2])),round(t,1),"\n")
