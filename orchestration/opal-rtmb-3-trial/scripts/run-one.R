a <- commandArgs(TRUE); v <- a[1]; n <- a[2]; f <- a[3]; S <- dirname(dirname(dirname(a[4]))); out <- a[4]
src <- file.path(S, paste0("w", v))
suppressMessages({library(testthat); library(opal)})
stopifnot(format(packageVersion("RTMB")) == c(old="2.0", new="3.0")[[n]],
          format(packageVersion("TMB")) == c(old="1.9.25", new="1.9.27")[[n]])
setwd(file.path(src, "tests/testthat"))
t0 <- proc.time()[[3]]
res <- tryCatch(testthat::test_file(f, package = "opal", load_package = "installed",
  reporter = ListReporter$new(), stop_on_failure = FALSE), error = identity)
tab <- if (inherits(res, "error")) list(crash = conditionMessage(res)) else {
  lapply(unclass(res), function(x) list(test = x$test, results = lapply(x$results, function(r)
    list(class = class(r)[1], message = conditionMessage(r)))))
}
saveRDS(list(res = tab, secs = proc.time()[[3]] - t0,
             versions = sapply(c("opal","RTMB","TMB"), function(p) format(packageVersion(p)))), out)
