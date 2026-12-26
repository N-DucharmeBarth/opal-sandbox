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
        expect_equal(b[m, "nll"], nll, tolerance = 5e-4)       # SS3's report and par file differ slightly
        expect_lt(b[m, "gradient"], 1e-3)
        expect_gt(b[m, "ssb0_se"], 0)
    }
})

# SS3's own report of the last step, and the reports inside the stored opal fits
report = readLines(file.path(dir_case, "model-files", "ss3", "07-age-selectivity", "Report.sso"))
derived = function(label) {
    x = strsplit(trimws(grep(paste0("^", label, " "), report, value = TRUE)[1]), " +")[[1]]
    as.numeric(x[2])
}
ssb_ss3 = vapply(paste0("SSB_", 1956:2025), derived, 0)
fit = function(j) readRDS(file.path(dir_case, "model-files", "opal", paste0("satl-alb-", j, "-fit.rds")))
taken_by_age = function(rp) max(apply(rp$hrate_ysfa[, 1, , ], c(1, 3), sum))

test_that("no jittered SS3 run is better than its bridge step, none is a copy, and all take the catch", {
    ok = runs[is.finite(runs$nll), ]
    expect_true(all(table(ok$model) >= 7))
    expect_true(all(ok$nll > ok$nll_step - 0.01))
    expect_false(anyDuplicated(ok[c("model", "gradient")]) > 0)
    expect_gt(min(ok$least_taken), 0.98)
})

test_that("opal reproduces the last SS3 step at its estimates", {
    rel = abs(opal$o0$ssb$opal / ssb_ss3 - 1)
    expect_lt(max(rel), 0.005)
    expect_lt(max(rel[15:70]), 0.001)                           # from 1970
    expect_lt(opal$o0$selectivity, 1e-4)
    expect_lt(max(abs(opal$o0$length$opal - opal$o0$length$ss3)), 0.15)
    expect_equal(o["O0", "msy"], derived("Dead_Catch_MSY"), tolerance = 5e-4)
    expect_equal(o["O0", "ssb_msy"], derived("SSB_MSY"), tolerance = 5e-4)
})

test_that("the fitted opal model agrees with SS3", {
    f = fit("o1")
    expect_equal(f$nll, o["O1", "nll"], tolerance = 1e-8)
    expect_lt(max(abs(f$report$spawning_biomass_y / ssb_ss3 - 1)), 0.05)
    expect_lt(o["O1", "gradient"], 1e-6)
    expect_lt(taken_by_age(f$report), 1)
    expect_equal(opal$session$opal, "0.2.9001")
})

test_that("selectivity by length: above SS3 step 06, and part of it is opal's harvest limit", {
    f3 = fit("o3")$report
    f3a = fit("o3a")$report
    ss3_06 = b["06-catch-pulse", "ssb2024"]
    expect_equal(f3$spawning_biomass_y[69], o["O3", "ssb2024"], tolerance = 1e-8)
    expect_equal(f3a$spawning_biomass_y[69], o["O3a", "ssb2024"], tolerance = 1e-8)
    expect_gt(f3a$spawning_biomass_y[69], 1.5 * ss3_06)          # the limit is not the whole difference
    expect_gt(f3$spawning_biomass_y[69], 1.1 * f3a$spawning_biomass_y[69])
    expect_equal(o["O3", "max_sum_rate"], 1, tolerance = 0.01)   # O3 is held by the sum of the rates
    expect_lt(taken_by_age(f3), 0.6)                             # although no age class is used up
    expect_equal(taken_by_age(f3a), 0.95, tolerance = 0.01)
})

test_that("with the curve by length kept, opal agrees with SS3 step 06", {
    x = as.data.frame(opal$o0_length); x = x[x$model == "O0_length_kept", ]
    expect_equal(x$ssb2024_ss3[1], b["06-catch-pulse", "ssb2024"], tolerance = 1e-4)
    expect_lt(x$ssb_max_diff[1], 0.01)
    expect_lt(max(abs(x$length_opal - x$length_ss3)), 0.15)
    f = fit("o3la")$report
    s6 = as.data.frame(bridge$series); s6 = s6[s6$model == "06-catch-pulse" & s6$year <= 2024, ]
    expect_equal(f$spawning_biomass_y[s6$year - 1955], s6$ssb, tolerance = 0.01)
    expect_equal(fit("o3l")$report$spawning_biomass_y[69], o["O3L", "ssb2024"], tolerance = 1e-8)
})
