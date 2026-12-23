# Task 1 (cont.): where does sdreport's time go? fixed part vs per reported value.
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); par <- x$fit$opt$par
H <- readRDS(file.path(OUT, "hessian.rds"))$H
sets <- list(`4 series (1028)` = NULL,
  `+age 4 only (1284)` = list(age_range = c(4L, 4L)),
  `+ages 4-10 (2820)` = list(age_range = c(4L, 10L)),
  `+all ages (8196)` = list(numbers = TRUE),
  `+all ages + rec + vuln (8708)` = list(numbers = TRUE, recruitment = TRUE, vuln_fishery = 1L))
rows <- list()
for (nm in names(sets)) {
  x2 <- x; x2$data$report_extra <- sets[[nm]]
  o <- opal:::.opal_obj_make_runtime(x2)
  # time the ADREPORT tape on its own (what sdreport re-tapes)
  t_tape_ad <- system.time(obj_ad <- o$env$MakeADFunObject(o$env$data, o$env$parameters, o$env$reportenv, ADreport = TRUE, random = NULL))[["elapsed"]]
  times <- numeric(3); for (i in 1:3) times[i] <- system.time(s <- sdreport(o, par.fixed = par, hessian.fixed = H, getReportCovariance = FALSE))[["elapsed"]]
  t_full <- system.time(s2 <- sdreport(o, par.fixed = par, hessian.fixed = H))[["elapsed"]]
  rows[[nm]] <- data.frame(set = nm, n = length(s$value), adreport_tape_sec = t_tape_ad,
    sdrep_nocov_sec = median(times), sdrep_withcov_sec = t_full)
  print(rows[[nm]]); flush.console()
}
saveRDS(do.call(rbind, rows), file.path(OUT, "01b-sdreport-cost.rds"))
