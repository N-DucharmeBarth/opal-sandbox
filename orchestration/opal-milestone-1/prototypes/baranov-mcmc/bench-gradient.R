# Quiet benchmark of one gradient evaluation per method (median over NREP
# batches of 10 calls at the method's starting values), run alone on the machine. The NUTS
# runs shared 4 cores among up to 5 processes, so their wall times are not
# comparable; time per ESS in results.csv = gradient calls per ESS x this.
# Rscript --no-init-file bench-gradient.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))

dat <- shark_data()
nrep <- as.integer(Sys.getenv("NREP", "30"))   # each rep times 10 calls
meths <- c("baranov_k2", "baranov_k3", "baranov_k6", "baranov_k25", "pope_1", "pope_4",
           "pope_1_nocap", "estf05_c", "estf05_nc", "estf01_c", "baranov_k3_scaled")
rows <- lapply(meths, function(m) {
  obj <- shark_obj(method_cfgs[[m]](), dat)
  x <- obj$par
  for (i in 1:5) obj$gr(x)                       # warm up
  tt <- vapply(seq_len(nrep), function(i) system.time(for (j in 1:10) obj$gr(x))[["elapsed"]] / 10, 0)
  cat(m, median(tt) * 1000, "\n")
  data.frame(method = m, npar = length(x), ms_per_grad_quiet = median(tt) * 1000,
             ms_per_grad_q90 = unname(quantile(tt, 0.9)) * 1000)
})
out <- do.call(rbind, rows)
print(out, digits = 3)
write.csv(out, file.path(proto_dir, "bench-gradient.csv"), row.names = FALSE)
