# Collects tests 1, 2, 2b, 3 (every cache/nuts-*.csv) and 4 into results.csv
# in long form (test, case, method, metric, value), and adds time per ESS
# from the quiet gradient benchmark (bench-gradient.csv): the NUTS runs
# shared the cores with other runs, so their wall times are not comparable.
# Rscript --no-init-file make-results.R
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
rd <- function(f) read.csv(file.path(here, f), check.names = FALSE, stringsAsFactors = FALSE)
long <- function(d) {
  id <- c("test", "case", "method")
  v <- setdiff(names(d), id)
  do.call(rbind, lapply(v, function(m) data.frame(d[id], metric = m,
    value = suppressWarnings(as.numeric(d[[m]])))))
}
tabs <- list(rd("test1.csv"), rd("test2.csv"), rd("test2b.csv"), rd("test4.csv"))
bench <- if (file.exists(file.path(here, "bench-gradient.csv"))) rd("bench-gradient.csv")
nuts <- lapply(list.files(file.path(here, "cache"), "^nuts-.*\\.csv$", full.names = TRUE), function(f) {
  d <- read.csv(f, check.names = FALSE, stringsAsFactors = FALSE)
  if (!is.null(bench)) {
    ms <- bench$ms_per_grad_quiet[match(d$method, bench$method)]
    d$ms_per_grad_quiet <- ms
    d$s_per_ess_dep_quiet <- d$n_grad * ms / 1000 / d$ess_dep
    d$s_per_ess_ssbT_quiet <- d$n_grad * ms / 1000 / d$ess_ssbT
    d$s_per_ess_min_quiet <- d$n_grad * ms / 1000 / d$ess_bulk_min_all
  }
  d$grad_per_ess_dep <- d$n_grad / d$ess_dep
  d
})
out <- do.call(rbind, lapply(c(tabs, nuts), long))
out <- out[!is.na(out$value) | out$metric %in% c("nll", "max_cres"), ]
write.csv(out, file.path(here, "results.csv"), row.names = FALSE)
cat(nrow(out), "rows\n")
