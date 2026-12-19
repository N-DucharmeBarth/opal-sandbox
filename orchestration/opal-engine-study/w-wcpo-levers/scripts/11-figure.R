# Figure: wall time per configuration (panel A) and peak memory with/without Hessian compression (panel B). Reads output/11-summary.rds written by 11-summarise.R.
.libPaths(c("/opt/renv46/lib/R/library", .libPaths())); suppressPackageStartupMessages(library(ggplot2)); library(patchwork)
W <- "/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers"; s <- readRDS(file.path(W, "output/11-summary.rds"))
a <- s$time_table; a$label <- factor(a$label, levels = rev(a$label)); a$kind <- factor(a$kind, levels = c("measured", "estimated"))
pa <- ggplot(a, aes(label, hours, fill = kind, alpha = kind)) + geom_col(width = 0.6, colour = "grey20") + coord_flip() +
  geom_text(aes(label = sprintf("%.1f h%s", hours, ifelse(kind == "estimated", " (estimated)", ""))), hjust = -0.05, size = 3.6, alpha = 1) +
  scale_fill_manual(values = c(measured = "#2a6f97", estimated = "#e9c46a"), name = NULL) + scale_alpha_manual(values = c(measured = 1, estimated = 0.55), guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.35))) + labs(x = NULL, y = "wall time to a converged Laplace fit (hours; one core, load about 1)", title = "A. Time per configuration") + theme_minimal(base_size = 12) + theme(legend.position = "bottom", panel.grid.major.y = element_blank())
m <- s$mem_table; m$label <- factor(m$label, levels = m$label)
pb <- ggplot(m, aes(label, gb, fill = status)) + geom_col(width = 0.5, colour = "grey20") + geom_text(aes(label = txt), vjust = -0.4, size = 3.6) +
  scale_fill_manual(values = c(measured = "#2a6f97", `over cap` = "#c1121f"), name = NULL) + scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +
  labs(x = NULL, y = "peak resident set (GB)", title = "B. Memory: random-effect build + one objective call") + theme_minimal(base_size = 12) + theme(legend.position = "bottom", panel.grid.major.x = element_blank())
ggsave(file.path(W, "fig-time-per-configuration.png"), pa + pb + plot_layout(widths = c(1.6, 1)), width = 12, height = 4.8, dpi = 150, bg = "white")
