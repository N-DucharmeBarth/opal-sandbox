# Atlantic bigeye: the SS3 bridge and the opal models built on it
# (scripts 03 and 04 of case-studies/atl-bet). Each block is skipped if its files are not there.

library(testthat)

dir_case = file.path(this.path::this.proj(), "case-studies", "atl-bet")
file_of = function(...) file.path(dir_case, ...)
cache_path = function(x) file_of("vignettes", "data", paste0("atl-bet-", x, ".rds"))
report_path = function(step) file_of("model-files", "ss3", step, "Report.sso")
fit_path = function(j) file_of("model-files", "opal", paste0("atl-bet-", j, "-fit.rds"))
need = function(...) for (f in c(...)) skip_if_not(file.exists(f), paste("not found:", basename(f)))

by_model = function(x) {
    x = as.data.frame(x)
    rownames(x) = x$model
    x
}
steps = c("00-rebuild", "01-lengths", "02-fleet-split", "03-double-normal", "04-quarters", "05-growth",
          "06-length-grid", "07-index-start", "08-catch-pulse", "09-age-selectivity")
bridge = function() by_model(readRDS(cache_path("ss3-bridge-cache"))$summary)
opal_cache = function() readRDS(cache_path("opal-cache"))

# SS3's own report of a step: derived quantities, and the length likelihood by fleet
derived = function(report, labels) {
    x = strsplit(trimws(grep("^(SSB|Dead_Catch)_[A-Za-z0-9]+ ", report, value = TRUE)), " +")
    first = !duplicated(vapply(x, `[`, "", 1L))
    v = as.numeric(vapply(x, `[`, "", 2L))[first]
    names(v) = vapply(x, `[`, "", 1L)[first]
    unname(v[labels])
}
length_like = function(report) {
    x = strsplit(trimws(grep("^ *Length_like:", report, value = TRUE)[1]), " +")[[1]]
    as.numeric(x[-(1:2)])                                       # by fleet, without the total
}
taken_by_age = function(rp) max(apply(rp$hrate_ysfa[1:296, 1, , ], c(1, 3), sum))

test_that("the committed SS3 files are the models of the cache", {
    need(cache_path("ss3-bridge-cache"), file_of("model-files", "ss3", steps, "ss3.par"))
    b = bridge()
    expect_equal(b$model, steps)
    for (m in steps) {
        par = readLines(file_of("model-files", "ss3", m, "ss3.par"), n = 1L)
        expect_equal(b[m, "nll"], as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", par)))
        expect_lt(b[m, "gradient"], 1e-3)
        expect_gt(b[m, "ssb0_se"], 0)
        expect_gt(b[m, "ssb2023_se"], 0)
    }
    for (m in steps[9:10]) {
        need(report_path(m))
        x = derived(readLines(report_path(m)), c("SSB_Virgin", "SSB_293", "Dead_Catch_MSY"))
        expect_equal(unlist(b[m, c("ssb0", "ssb2023", "msy")], use.names = FALSE), x * c(1, 1, 4), tolerance = 1e-6)    # MSY per year
    }
})

test_that("each bridge step is the best of its starts and takes the whole catch", {
    need(cache_path("ss3-bridge-cache"), cache_path("ss3-bridge-starts"))
    b = bridge()
    runs = as.data.frame(readRDS(cache_path("ss3-bridge-starts")))
    runs = runs[is.finite(runs$nll), ]
    expect_setequal(unique(runs$step), steps[4:10])
    for (m in steps[4:10]) {
        x = runs[runs$step == m, ]
        expect_gte(nrow(x), 3L)
        expect_equal(b[m, "nll"], min(x$nll), tolerance = 0.011 / b[m, "nll"])
        expect_gt(x$least_taken[which.min(x$nll)], 0.98)
        jitter = x[grepl("^jitter", x$start), ]                  # SS3 seeds from the clock: no copies
        expect_false(anyDuplicated(jitter$gradient) > 0)
    }
})

test_that("opal reproduces the last SS3 step at its estimates", {
    need(cache_path("opal-cache"), report_path(steps[10]))
    opal = opal_cache()
    o = by_model(opal$summary)
    report = readLines(report_path(steps[10]))
    ssb_ss3 = derived(report, paste0("SSB_", 1:297))
    expect_false(anyNA(ssb_ss3))
    expect_lt(max(abs(opal$o0$ssb$opal / ssb_ss3 - 1)), 0.001)
    expect_lt(opal$o0$selectivity, 1e-3)
    len = as.data.frame(opal$o0$length)
    expect_equal(nrow(len), 24L)                                 # all fleets but 21
    expect_lt(max(abs(len$opal - length_like(report)[len$fleet])), 3)
    expect_equal(o["O0", "msy"], 4 * derived(report, "Dead_Catch_MSY"), tolerance = 1e-3)
    expect_equal(o["O0", "ssb_msy"], derived(report, "SSB_MSY"), tolerance = 1e-3)
    expect_equal(o["O0", "ssb2023"], ssb_ss3[293], tolerance = 1e-3)
    expect_equal(opal$session$opal, "0.2.9001")
    expect_match(opal$session$opal_commit, "^c03ff47a")
})

test_that("the cache holds the stored opal fits, and they converged", {
    need(cache_path("opal-cache"), fit_path(c("o1", "o3", "o4")))
    opal = opal_cache()
    o = by_model(opal$summary)
    series = as.data.frame(opal$series)
    expect_true(all(c("O0", "O1", "O3", "O4") %in% o$model))
    for (m in setdiff(o$model, "O0")) {
        need(fit_path(tolower(m)))
        f = readRDS(fit_path(tolower(m)))
        expect_equal(f$nll, o[m, "nll"], tolerance = 1e-8)
        expect_equal(f$report$spawning_biomass_y[293], o[m, "ssb2023"], tolerance = 1e-8)
        expect_equal(f$report$spawning_biomass_y, series$ssb[series$model == m], tolerance = 1e-8)
        expect_lt(o[m, "gradient"], 0.05)
        expect_gte(min(f$starts$nll, na.rm = TRUE), f$nll - 0.001)          # the best start is kept
        expect_lt(taken_by_age(f$report), 1)                     # no more fish taken than there are
        expect_match(f$opal_commit, "^c03ff47a")
    }
})

test_that("the fitted opal model agrees with the last SS3 step", {
    need(cache_path("opal-cache"), fit_path("o1"), report_path(steps[10]))
    o = by_model(opal_cache()$summary)
    ssb_ss3 = derived(readLines(report_path(steps[10])), paste0("SSB_", 1:297))
    expect_lt(max(abs(readRDS(fit_path("o1"))$report$spawning_biomass_y / ssb_ss3 - 1)), 0.05)
    expect_lte(o["O1", "nll"], o["O0", "nll"])                   # the fit is at least as good as SS3's estimates
})

test_that("O1a and O3a exist exactly when opal's harvest limit is active", {
    need(cache_path("opal-cache"), fit_path(c("o1", "o3", "o3l")))
    o = opal_cache()$summary$model
    for (m in c("O1", "O3", "O3L")) {
        active = sum(readRDS(fit_path(tolower(m)))$report$lp_penalty) > 1e-6
        expect_equal(paste0(m, "a") %in% o, active)
    }
})

test_that("with the curve by length kept, opal agrees with SS3 step 08", {
    need(cache_path("opal-cache"), fit_path("o3l"), report_path(steps[9]))
    report = readLines(report_path(steps[9]))
    x = as.data.frame(opal_cache()$o0_length)
    x = x[x$model == "O0_length_kept", ]
    expect_equal(x$ssb2023_ss3[1], derived(report, "SSB_293"), tolerance = 1e-6)
    expect_equal(x$length_ss3, length_like(report)[x$fleet], tolerance = 1e-6)
    expect_lt(x$ssb_max_diff[1], 0.002)
    expect_lt(abs(sum(x$length_opal) / sum(x$length_ss3) - 1), 0.005)
    ssb_ss3 = derived(report, paste0("SSB_", 1:297))
    expect_lt(max(abs(readRDS(fit_path("o3l"))$report$spawning_biomass_y / ssb_ss3 - 1)), 0.05)      # fitted
})
