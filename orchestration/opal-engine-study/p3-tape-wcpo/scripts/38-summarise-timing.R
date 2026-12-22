# Table of the timing runs (markdown to stdout, csv to output/)
OUT <- "/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/output"
rows <- list(); for (ds in c("wcpo", "ioyft")) for (lab in c("base", "lik", "dyn", "all")) { f <- file.path(OUT, sprintf("33-timing-%s-%s.rds", ds, lab)); if (!file.exists(f)) next; x <- readRDS(f)
  rows[[length(rows) + 1]] <- data.frame(dataset = ds, config = lab, tape_joint = x$tape_joint, build_joint_s = x$build_joint_s, grad_joint_ms = 1000 * x$grad_joint_median,
    build_laplace_s = x$build_laplace_s, fn_first_s = x$fn_first_s, laplace_fn_s = x$laplace_calls[2, "fn"], laplace_gr_s = x$laplace_calls[2, "gr"], laplace_gr_first_s = x$laplace_calls[1, "gr"],
    inner_hessian_s = if (is.null(x$inner_hessian_s)) NA else median(x$inner_hessian_s[-1]), peak_mb = x$hwm_laplace_mb, load_start = x$load_start, load_end = x$load_end, objective_laplace = x$objective_laplace) }
d <- do.call(rbind, rows); write.csv(d, file.path(OUT, "33-timing-summary.csv"), row.names = FALSE)
for (ds in unique(d$dataset)) { z <- d[d$dataset == ds, ]; b <- z[z$config == "base", ]
  cat(sprintf("\n%s\n| config | tape lines | build joint (s) | joint gradient (ms) | build Laplace (s) | first Laplace objective (s) | Laplace objective, steady (s) | Laplace gradient, 2nd call (s) | inner Hessian, steady (s) | peak resident (MB) | load |\n|---|---|---|---|---|---|---|---|---|---|---|\n", ds))
  for (i in seq_len(nrow(z))) { r <- z[i, ]; pc <- function(v, bv) if (r$config == "base") "" else sprintf(" (%+.0f%%)", 100 * (v / bv - 1))
    cat(sprintf("| %s | %s%s | %.1f | %.1f%s | %.1f | %.1f | %.1f%s | %.1f%s | %.1f%s | %.0f%s | %.2f-%.2f |\n", r$config, format(r$tape_joint, big.mark = ","), pc(r$tape_joint, b$tape_joint), r$build_joint_s, r$grad_joint_ms, pc(r$grad_joint_ms, b$grad_joint_ms),
      r$build_laplace_s, r$fn_first_s, r$laplace_fn_s, pc(r$laplace_fn_s, b$laplace_fn_s), r$laplace_gr_s, pc(r$laplace_gr_s, b$laplace_gr_s), r$inner_hessian_s, pc(r$inner_hessian_s, b$inner_hessian_s), r$peak_mb, pc(r$peak_mb, b$peak_mb), r$load_start, r$load_end)) } }
