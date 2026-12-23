# Usage: Rscript compare.R <opal tree> <out prefix>
args <- commandArgs(TRUE)
pkgload::load_all(args[1], quiet = TRUE)
library(ggplot2)
lf <- as.data.frame(opaka_lf)
wide <- reshape(lf[, c("fishery", "year", "month", "ts", "bin", "value")],
  idvar = c("fishery", "year", "month", "ts"), timevar = "bin", direction = "wide")
names(wide) <- sub("^value\\.", "", names(wide))
inputs0 <- opaka_quickstart_inputs()
nf <- inputs0$data$n_fishery
d <- prep_lf_data(inputs0$data, wide, lf_minbin = rep(5L, nf), lf_maxbin = rep(12L, nf))
obj <- opal_obj(d, inputs0$parameters, inputs0$map)
fit <- opal_fit(obj, control = list(eval.max = 2000, iter.max = 2000))
rt <- opal_rtmb(fit, fresh = TRUE)
par <- rt$env$last.par.best
res <- list(objective = rt$fn(par), report_nll = rt$report(par)$lf_nll,
  scheme_edges = d$lf_scheme_edges, native = d$lf_native_i)
p <- plot_composition(fit, "lf", fishery = 1, scale = "density")
res$plot_data <- p$data
osa <- opal_derived(opal_osa(fit), "osa")$residuals
res$osa <- osa
# Article examples (no pooled tails): plot data must not change.
inputs <- opal_example_inputs()
coarse_lf <- data.frame(fishery = 1L, year = c(2001L, 2001L, 2002L, 2002L, 2002L),
  month = 1L, ts = c(1L, 1L, 2L, 2L, 2L), bin_lower = c(20, 60, 20, 40, 60),
  bin_upper = c(60, 80, 40, 60, 80), count = c(85, 35, 20, 60, 40))
coarse_fit <- opal_fit(opal_obj(prep_lf_data(inputs$data, coarse_lf), inputs$parameters, inputs$map))
res$article_coarse <- plot_composition(coarse_fit, "lf")$data
res$article_example <- plot_composition(opal_fit(opal_obj(inputs$data, inputs$parameters, inputs$map)), "lf")$data
saveRDS(res, paste0(args[2], ".rds"))
yrs <- head(unique(p$data$year), 6)
q <- plot_composition(fit, "lf", fishery = 1, scale = "density")
q$data <- q$data[q$data$year %in% yrs, ]
ggsave(paste0(args[2], ".png"), q + ggtitle(basename(args[2])), width = 8, height = 5, dpi = 100)
