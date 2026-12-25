# The rebuilt South Atlantic albacore model against the results printed in
# SCRS/2026/156 (Tables 3-4) and SCRS/2026/010 (Table 2, p. 6).

library(testthat)

dir_case = file.path(this.path::this.proj(), "case-studies", "satl-alb")
cache = readRDS(file.path(dir_case, "vignettes", "data", "satl-alb-ss3-rebuild-cache.rds"))
s = as.data.frame(cache$summary)
rownames(s) = s$model
printed = read.csv(file.path(dir_case, "model-files", "reference", "reports", "status-sa-table2.csv"))

test_that("the committed SS3 files are the models of the cache", {
    for (m in c("00-rebuild", "00-rebuild-no-brury", "00-rebuild-no-ctp2")) {
        par = readLines(file.path(dir_case, "model-files", "ss3", m, "ss3.par"), n = 1L)
        nll = as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", par))
        expect_equal(s[m, "nll"], nll, tolerance = 1e-5)
        expect_lt(s[m, "gradient"], 1e-3)
        expect_gt(s[m, "ssb0_se"], 0)
    }
})

test_that("the reference model reproduces the printed scale and status", {
    r = s["00-rebuild", ]
    expect_equal(r$ssb0, 119080, tolerance = 0.01)
    expect_equal(r$msy, 24333.3, tolerance = 0.01)
    expect_equal(r$f_fmsy, 0.90, tolerance = 0.02)
    expect_equal(r$ssb2025 / r$ssb_msy, 0.94, tolerance = 0.04)
    x = cache$series[cache$series$model == "00-rebuild", ]
    x = x[match(printed$year, x$year), ]
    end_of_year = x$ssb_next / x$ssb_msy
    expect_true(all(end_of_year > printed$ssb_lci & end_of_year < printed$ssb_uci))
    expect_true(all(x$f_fmsy > printed$f_lci & x$f_fmsy < printed$f_uci))
})

test_that("no jitter run finds a better minimum", {
    j = s[grepl("^jitter", s$model), "nll"]
    expect_length(j, 12L)
    expect_gt(min(j), s["00-rebuild", "nll"] - 0.01)
})
