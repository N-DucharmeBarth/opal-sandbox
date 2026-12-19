# Step 3b child: build the random-effect objective and call it once (taping, first RE Hessian, inner solve), report peak resident set.
# Run under prlimit --as=; W_COMPRESS=0/1 sets tmbad.sparse_hessian_compress.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
P <- readRDS(file.path(OUT, "11-pen-summary.rds"))$parameters
cat("compress", Sys.getenv("W_COMPRESS"), " load", load1(), "\n"); t0 <- now()
obj <- re_obj(P); cat(sprintf("after build: %.1f s, rss %.0f MB, hwm %.0f MB\n", now() - t0, rss_mb(), hwm_mb())); flush.console()
v <- obj$fn(obj$par); cat(sprintf("after objective call: value %.6f, %.1f s, rss %.0f MB, hwm %.0f MB\n", v, now() - t0, rss_mb(), hwm_mb()))
cat(sprintf("RESULT hwm_mb=%.0f sec=%.1f value=%.6f\n", hwm_mb(), now() - t0, v))
