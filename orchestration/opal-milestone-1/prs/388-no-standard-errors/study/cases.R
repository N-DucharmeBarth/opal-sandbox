S <- commandArgs(TRUE)[1]; source(file.path(S, "common.R"))
which <- commandArgs(TRUE)[2]
o <- readRDS(file.path("/home/user/opal-sandbox/case-studies", which, "vignettes/data", paste0(which, "-opal-fits.rds")))
for (n in intersect(c("O1", "O2"), names(o))) {
  fit <- o[[n]]; lab <- paste(which, n)
  t0 <- Sys.time()
  ref <- tryCatch(state(fit), error = function(e) { cat(conditionMessage(e), "\n"); NULL })
  if (is.null(ref)) next
  out <- row(paste(lab, "stored optimum"), ref, ref)
  print(out, row.names = FALSE); flush(stdout())
  for (f in c(0.02, 0.1, 0.5)) {
    r <- tryCatch(row(sprintf("%s, estimates + %g * N(0,1)", lab, f), state(off(fit, f)), ref),
                  error = function(e) { cat(conditionMessage(e), "\n"); NULL })
    if (!is.null(r)) { out <- rbind(out, r); print(r, row.names = FALSE); flush(stdout()) }
  }
  saveRDS(out, file.path(S, paste0(which, "-", n, ".rds")))
  print(Sys.time() - t0)
}
