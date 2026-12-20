# Smoothness along log_B0 and infeasible catch on opakapaka (#351 reproductions).
# Rscript --no-init-file 03-smooth-infeasible.R <proto-lib>
# For each form (dev loop with catch=pope = dev; plain walk with each cap): objective, gradient wrt log_B0,
# central finite difference, max total harvest rate, negative numbers at age, posfun penalty, along log_B0 + d.
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))
forms <- list(dev = c("loop", "pope"), pope = c("walk", "pope"), full = c("walk", "pope_cap_full"),
              survivors = c("walk", "pope_cap_survivors"), softmin = c("walk", "pope_cap_softmin"), scalar = c("walk", "pope_cap_scalar"), baranov = c("walk", "baranov_solve"))
ds <- sort(unique(c(seq(0, -3, by = -0.25), seq(-0.6, -1.2, by = -0.05))), decreasing = TRUE)
rows <- list()
for (fm in names(forms)) {
  options(opal.proto.dyn = forms[[fm]][1], opal.proto.catch = forms[[fm]][2])
  inp <- proto_inputs("opaka"); ob <- proto_obj(inp)
  p0 <- ob$par; ib <- which(names(p0) == "log_B0")
  for (d in ds) {
    p <- p0; p[ib] <- p0[ib] + d
    fn <- tryCatch(as.numeric(ob$fn(p)), error = function(e) NaN)
    gr <- tryCatch(as.numeric(ob$gr(p))[ib], error = function(e) NaN)
    h <- 1e-5; pp <- p; pm <- p; pp[ib] <- p[ib] + h; pm[ib] <- p[ib] - h
    fd <- tryCatch((as.numeric(ob$fn(pp)) - as.numeric(ob$fn(pm))) / (2 * h), error = function(e) NaN)
    ob$fn(p); r <- tryCatch(ob$report(p), error = function(e) NULL)
    rows[[length(rows) + 1]] <- data.frame(form = fm, d_logB0 = d, objective = fn, grad_logB0 = gr, fd_logB0 = fd,
      max_hrate = if (is.null(r)) NA else max(r$hrate_ysa), min_number = if (is.null(r)) NA else min(r$number_ysa),
      n_neg = if (is.null(r)) NA else sum(r$number_ysa < 0), lp_penalty = if (is.null(r)) NA else as.numeric(r$lp_penalty))
  }
}
tab <- do.call(rbind, rows); print(tab[tab$d_logB0 %in% c(0, -1, -1.5, -3), ], digits = 8, row.names = FALSE)
write.csv(tab, "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/b/output/03-smooth-opaka.csv", row.names = FALSE)
