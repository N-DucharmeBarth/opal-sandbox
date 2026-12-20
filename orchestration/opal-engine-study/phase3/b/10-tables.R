# Markdown tables from output/*.csv for results.md
d <- read.csv("output/cost-b-all.csv"); d <- d[!grepl("^lap", d$label), ]
cat("### joint tape and gradient (each against the same dynamics with catch = pope)\n\n| model | dynamics | form | tape lines | vs pope | joint gradient s | vs pope | load |\n|---|---|---|---|---|---|---|---|\n")
for (m in c("opaka", "ioyft", "wcpo")) for (dy in c("walk", "lean")) {
  x <- d[d$model == m & grepl(paste0("^", dy, "-"), d$label), ]; b <- x[x$label == paste0(dy, "-pope"), ]
  for (i in seq_len(nrow(x))) cat(sprintf("| %s | %s | %s | %s | %+.1f %% | %.4f | %+.0f %% | %.2f-%.2f |\n", m, dy, sub(paste0("^", dy, "-"), "", x$label[i]),
    format(x$tape_joint[i], big.mark = ","), 100 * (x$tape_joint[i] / b$tape_joint - 1), x$grad_joint_median_s[i], 100 * (x$grad_joint_median_s[i] / b$grad_joint_median_s - 1), x$load_start[i], x$load_end[i]))
}
e <- do.call(rbind, lapply(list.files("output", "^exact-.*csv$", full.names = TRUE), read.csv))
cat("\n### exactness against the same options with catch = pope\n\n| form | dynamics | model | objective identical | gradient identical | objective rel. diff | gradient rel. diff (max) |\n|---|---|---|---|---|---|---|\n")
for (i in seq_len(nrow(e))) cat(sprintf("| %s | %s | %s | %s | %s | %.1e | %.1e |\n", sub("-(walk|lean)$", "", e$label[i]), sub(".*-", "", e$label[i]), e$model[i], e$fn_identical[i], e$gr_identical[i], e$fn_rel[i], e$gr_rel_max[i]))
l <- read.csv("output/cost-b-all.csv"); l <- l[grepl("^lap", l$label), ]
cat("\n### Laplace (deviations random, sigma_R free, compression on)\n\n| model | label | joint tape | Laplace objective | objective call s | gradient s | inner Hessian s | load |\n|---|---|---|---|---|---|---|---|\n")
for (i in seq_len(nrow(l))) cat(sprintf("| %s | %s | %s | %.6f | %.1f | %.1f | %.2f | %.2f-%.2f |\n", l$model[i], sub("^lap-", "", l$label[i]), format(l$tape_joint[i], big.mark = ","), l$objective_laplace[i], l$laplace_fn_s[i], l$laplace_gr_s[i], l$inner_hess_steady_s[i], l$load_start[i], l$load_end[i]))
