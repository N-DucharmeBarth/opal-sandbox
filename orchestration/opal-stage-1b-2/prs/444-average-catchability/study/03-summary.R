# Tables of the simulations (results/<scenario>-<first>-<last>.csv) for the notes. A fit without an estimate: B0 more than 20
# times the truth, the optimiser has not arrived (gradient above 0.01), or no standard error. Errors are of the log,
# of the sets in which every form has an estimate.
# Rscript --no-init-file 03-summary.R
for (scenario in c("all", "last15", "two", "sigma")) {
  files <- list.files("results", paste0("^", scenario, "-[0-9]+-[0-9]+[.]csv$"), full.names = TRUE)
  d <- do.call(rbind, lapply(files, read.csv))
  none <- !(d$B0 <= 20 * d$true_B0 & d$gradient <= 0.01 & !is.na(d$se)) | is.na(d$B0)
  forms <- unique(d$form)
  kept <- d[!d$set %in% d$set[none], ]
  error <- function(form, what) {
    k <- kept[kept$form == form, ]
    log(k[[what]] / k[[paste0("true_", what)]])
  }
  out <- do.call(rbind, lapply(forms, function(form) {
    b <- error(form, "B0")
    l <- error(form, "last")
    k <- kept[kept$form == form, ]
    s <- k$sigma_r
    data.frame(form = form, no_estimate = sum(none[d$form == form]), rmse_B0 = sqrt(mean(b^2)),
               median_abs_B0 = stats::median(abs(b)), median_B0 = stats::median(b),
               covered = mean(abs(b) < 1.96 * k$se), rmse_last = sqrt(mean(l^2)),
               median_abs_last = stats::median(abs(l)),
               sigma_r = if (anyNA(s)) NA else stats::median(s), seconds = stats::median(d$time[d$form == form]))
  }))
  cat("\n", scenario, ": ", length(unique(d$set)), " sets, ", length(unique(kept$set)),
      " with an estimate in every form\n", sep = "")
  print(out, digits = 3, row.names = FALSE)
  both <- abs(log(kept$B0[kept$form == "averaged"] / kept$B0[kept$form == "averaged, centred"]))
  cat("largest difference of B0 between the units when averaged:", signif(max(both), 2), "\n")
  change <- abs(error("averaged", "B0")) - abs(error("uncentred", "B0"))
  cat("absolute error of log B0, averaged minus uncentred: mean", signif(mean(change), 2), "SE",
      signif(stats::sd(change) / sqrt(length(change)), 2), "; smaller in", sum(change < 0), "of", length(change), "\n")
}
