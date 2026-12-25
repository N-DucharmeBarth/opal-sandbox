# South Atlantic albacore: the SS3 bridge and the opal models built on it
# (scripts 03 and 04 of case-studies/satl-alb).

library(testthat)

dir_case = file.path(this.path::this.proj(), "case-studies", "satl-alb")
cache_file = function(x) readRDS(file.path(dir_case, "vignettes", "data", paste0("satl-alb-", x, ".rds")))
bridge = cache_file("ss3-bridge-cache")
runs = as.data.frame(cache_file("ss3-bridge-jitter"))
opal = cache_file("opal-cache")
b = as.data.frame(bridge$summary); rownames(b) = b$model
o = as.data.frame(opal$summary); rownames(o) = o$model

test_that("the committed SS3 files are the models of the cache", {
    expect_equal(nrow(b), 8)
    for (m in b$model) {
        par = readLines(file.path(dir_case, "model-files", "ss3", m, "ss3.par"), n = 1L)
        nll = as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", par))
        expect_equal(b[m, "nll"], nll, tolerance = 5e-4)       # the report omits SS3's small bound penalties
        expect_lt(b[m, "gradient"], 1e-3)
        expect_gt(b[m, "ssb0_se"], 0)
    }
})

test_that("no jittered SS3 run is better than its bridge step, and none is a copy", {
    ok = runs[is.finite(runs$nll), ]
    expect_true(all(table(ok$model) >= 7))
    expect_true(all(ok$nll > ok$nll_step - 0.01))
    expect_false(anyDuplicated(ok[c("model", "gradient")]) > 0)
})

test_that("opal reproduces the last SS3 step at its estimates", {
    ssb = opal$o0$ssb
    rel = abs(ssb$opal / ssb$ss3 - 1)
    expect_lt(max(rel), 0.005)
    expect_lt(max(rel[ssb$year >= 1970]), 0.001)
    expect_lt(opal$o0$selectivity, 1e-4)
    expect_lt(max(abs(opal$o0$length$opal - opal$o0$length$ss3)), 0.15)
    expect_equal(o["O0", "msy"], b["07-age-selectivity", "msy"], tolerance = 5e-4)
    expect_equal(o["O0", "ssb_msy"], b["07-age-selectivity", "ssb_msy"], tolerance = 5e-4)
})

test_that("the fitted opal model agrees with SS3 and is the stored fit", {
    s = b["07-age-selectivity", ]
    expect_lt(abs(o["O1", "ssb2024"] - s$ssb2024), 0.5 * s$ssb2024_se)
    expect_lt(o["O1", "gradient"], 1e-6)
    expect_lt(o["O1", "max_age_taken"], 1)
    fit = readRDS(file.path(dir_case, "model-files", "opal", "satl-alb-o1-fit.rds"))
    expect_equal(fit$nll, o["O1", "nll"], tolerance = 1e-8)
    expect_equal(opal$session$opal, "0.2.9001")
})
