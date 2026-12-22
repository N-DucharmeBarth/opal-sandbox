suppressMessages(library(opal))
cat("opal", as.character(packageVersion("opal")), "\n")
chk <- function(name, data, par, map) {
  ir <- par$init_rdev_a
  n_ir <- length(ir)
  free <- if (is.null(ir)) 0 else if (!is.null(map$init_rdev_a)) sum(!is.na(map$init_rdev_a)) else n_ir
  iba <- data$init_bias_adj_a
  cat(sprintf("%-28s init_rdev_a: %3d (free %3d, nonzero %3d) | init_bias_adj_a: %s | bias_adj_y mean %s\n",
    name, n_ir, free, if (is.null(ir)) 0 else sum(ir != 0),
    if (is.null(iba)) "ABSENT (engine uses 0)" else sprintf("present, mean %.3f range %.3f-%.3f", mean(iba), min(iba), max(iba)),
    if (is.null(data$bias_adj_y)) "absent(1)" else sprintf("%.3f", mean(data$bias_adj_y))))
}
try({ q <- opaka_quickstart_inputs(); chk("opaka quickstart", q$data, q$parameters, q$map) })
for (nm in c("io_yft_data","wcpo_bet_data")) try({ d <- get(nm); chk(nm, d, list(init_rdev_a = d$init_rdev_a), list()) })
try(chk("opal_baseline", opal_baseline_data, opal_baseline_parameters, opal_baseline_map))
for (f in c("case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds",
            "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds",
            Sys.glob("case-studies/npo-bsh/vignettes/data/*opal-fits*.rds"),
            Sys.glob("case-studies/swpo-alb/vignettes/data/*opal-fits*.rds"),
            Sys.glob("case-studies/io-yft/vignettes/data/*.rds"))) {
  x <- tryCatch(readRDS(f), error = function(e) NULL); if (is.null(x)) next
  fits <- if (!is.null(x$data)) list(fit = x) else x
  for (k in names(fits)) { y <- fits[[k]]; if (!is.list(y) || is.null(y$data)) next
    par <- if (!is.null(y$parameters)) y$parameters else if (!is.null(y$obj)) NULL else NULL
    if (is.null(par)) par <- tryCatch(y$par_list, error=function(e) NULL)
    tryCatch(chk(paste(basename(f), k), y$data, if (is.null(par)) list(init_rdev_a=y$data$init_rdev_a) else par, if (is.null(y$map)) list() else y$map), error=function(e) cat(basename(f), k, "error", conditionMessage(e), "\n")) }
}
