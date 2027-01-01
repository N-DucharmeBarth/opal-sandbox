# Spawning biomass of the two case studies that have an SS3 result, against that result.
# Rscript 05-ss3-biomass.R (after 02-fit.R)
source("common.R")
ss3_ssb <- function(case, step, file) {
  l <- readLines(file.path(sandbox, "case-studies", case, "model-files/ss3", step, file))
  l <- grep("^ *SSB_(Virgin|[0-9]+) ", l, value = TRUE)
  d <- do.call(rbind, strsplit(trimws(l), " +"))
  v <- setNames(as.numeric(d[, 2]), sub("SSB_", "", d[, 1]))
  v[!duplicated(names(v))]
}
compare <- function(case, ssb, years) do.call(rbind, lapply(c("renormalise", "accumulate"), function(t) {
  f <- Filter(file.exists, paste0("results/fits/", case, "-", t, c("", "-from-other"), ".rds"))
  fits <- lapply(f, readRDS)
  x <- fits[[which.min(vapply(fits, `[[`, 1, "objective"))]]
  s <- x$report$spawning_output[seq_along(years)]
  d <- 100 * (s / ssb[as.character(years)] - 1)
  data.frame(case = case, value = t, unfished_pct = 100 * (exp(x$par[["log_B0"]]) / ssb[["Virgin"]] - 1),
             first_pct = d[[1]], last_pct = d[[length(d)]], mean_abs_pct = mean(abs(d)),
             depletion_last = s[length(s)] / exp(x$par[["log_B0"]]),
             depletion_last_ss3 = ssb[[as.character(max(years))]] / ssb[["Virgin"]]) }))
r <- rbind(compare("npo_swo", ss3_ssb("npo-swo", "07-index-month-1", "ss_summary.sso"), 1975:2021),
           compare("epo_bet", ss3_ssb("epo-bet", "01-no-regime", "Report.sso"), 17:204))
write.csv(r, "results/ss3-biomass.csv", row.names = FALSE)
print(r, digits = 4)
