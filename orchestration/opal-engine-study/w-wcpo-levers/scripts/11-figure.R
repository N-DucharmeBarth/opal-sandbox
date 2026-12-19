# Figure: wall time per configuration (panel A) and peak memory with/without Hessian compression (panel B).
.libPaths(c("/opt/renv46/lib/R/library", .libPaths())); suppressPackageStartupMessages(library(ggplot2)); library(patchwork)
W <- "/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers"; O <- file.path(W, "output")
d <- read.csv(file.path(O, "11-laplace-d-trajectory.csv")); def <- readRDS(file.path(O, "11-default-driver.rds"))
on <- readRDS(file.path(O, "11-ablate-zero-on.rds")); off <- readRDS(file.path(O, "11-ablate-zero-off.rds"))
n_it <- 36                                        # outer iterations (nlminb) that (d) ran before it was stopped (37 gradient calls)
t_d <- tail(d$sec, 1) / 3600                      # measured
r_gr <- off$laplace_gr_median / on$laplace_gr_median
t_default <- def$sec / def$opt$iterations * n_it / 3600   # per-iteration cost of the 12-iteration run x 36
s <- list(time_table = data.frame(label = c(sprintf("default driver (12 iterations measured,\nx%d: estimated)", n_it), sprintf("(d) without zero-cell skip\n(measured x %.2f gradient ratio)", r_gr), sprintf("(d) full: %d iterations, stopped\nat 37 gradient calls, not converged", n_it)),
                                    hours = c(t_default, t_d * r_gr, t_d), kind = c("estimated", "estimated", "measured")),
          mem_table = data.frame(label = c("compression on", "compression off"), gb = c(2.767, 9.233), status = c("measured", "over cap"), txt = c("2.8 GB", "> 13 GB cap\n(9.2 GB when it failed)")))
a <- s$time_table; a$label <- factor(a$label, levels = rev(a$label)); a$kind <- factor(a$kind, levels = c("measured", "estimated"))
pa <- ggplot(a, aes(label, hours, fill = kind, alpha = kind)) + geom_col(width = 0.6, colour = "grey20") + coord_flip() +
  geom_text(aes(label = sprintf("%.1f h%s", hours, ifelse(kind == "estimated", " (estimated)", ""))), hjust = -0.05, size = 3.6, alpha = 1) +
  scale_fill_manual(values = c(measured = "#2a6f97", estimated = "#e9c46a"), name = NULL) + scale_alpha_manual(values = c(measured = 1, estimated = 0.55), guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.35))) + labs(x = NULL, y = "wall time for 36 outer iterations (hours; one core, load about 1); no configuration converged", title = "A. Time for the same 36 iterations") + theme_minimal(base_size = 12) + theme(legend.position = "bottom", panel.grid.major.y = element_blank())
m <- s$mem_table; m$label <- factor(m$label, levels = m$label)
pb <- ggplot(m, aes(label, gb, fill = status)) + geom_col(width = 0.5, colour = "grey20") + geom_hline(yintercept = 13, linetype = "dashed") + annotate("text", x = 0.55, y = 13.6, label = "13 GB cap", hjust = 0, size = 3.4) + geom_text(aes(label = txt), vjust = -0.4, size = 3.4) +
  scale_fill_manual(values = c(measured = "#2a6f97", `over cap` = "#c1121f"), name = NULL) + scale_y_continuous(limits = c(0, 15), expand = expansion(mult = c(0, 0))) +
  labs(x = NULL, y = "peak resident set (GB)", title = "B. Peak memory, build + 1 call") + theme_minimal(base_size = 12) + theme(legend.position = "bottom", panel.grid.major.x = element_blank())
ggsave(file.path(W, "fig-time-per-configuration.png"), pa + pb + plot_layout(widths = c(1.6, 1)), width = 12, height = 4.8, dpi = 150, bg = "white")
