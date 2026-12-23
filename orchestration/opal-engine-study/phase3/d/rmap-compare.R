# Worker D: deviation-map cells (output/cells-rmap/): identity map against rdev = step (exact), year-4 map builds,
# sparsity; state space: the map is inert after D5.
D <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output/cells-rmap"
rd <- function(f) readRDS(file.path(D, f))
rel <- function(a, b) abs(a - b) / abs(b); grel <- function(a, b) if (length(a) != length(b)) NA else max(abs(a - b)) / max(1, abs(b))
s <- rd("ioyft-rmap-det-step.rds"); i <- rd("ioyft-rmap-det-identity.rds"); y <- rd("ioyft-rmap-det-year4.rds")
rs <- rd("trunc64-rmap-ran-step.rds"); ry <- rd("trunc64-rmap-ran-year4.rds")
row <- function(lab, x, ref) data.frame(cell = lab, fn = x$fn, fn_rel = if (is.null(ref)) NA else rel(x$fn, ref$fn),
  gr_rel = if (is.null(ref)) NA else grel(x$gr, ref$gr), fn_full_rel = if (is.null(ref)) NA else rel(x$fn_full, ref$fn_full),
  n_par = length(x$gr), tape = x$row$tape_est, inner_nnz = x$row$inner_nnz %||% NA, n_random = x$row$n_random %||% NA,
  nnz_L = x$row$nnz_L %||% NA, cap_finite = x$row$inf_fn_finite, simulate = x$row$simulate_ok, load = x$row$grad_load)
`%||%` <- function(a, b) if (is.null(a)) b else a
out <- rbind(row("ioyft det, rdev = step (rec)", s, NULL), row("ioyft det, identity map", i, s), row("ioyft det, year-4 map", y, NULL),
             row("prefix T=64 random, step", rs, NULL), row("prefix T=64 random, year-4 map", ry, rs))
print(out, row.names = FALSE)
write.csv(out, "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output/rmap-compare.csv", row.names = FALSE)
