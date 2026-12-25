# The rebuilt Atlantic bigeye model against the results printed in SCRS/2025/151
# (Tables 1, 5 and 6; misplaced rows of Table 6 put right, see the README).

library(testthat)

dir_case = file.path(this.path::this.proj(), "case-studies", "atl-bet")
cache = readRDS(file.path(dir_case, "vignettes", "data", "atl-bet-ss3-rebuild-cache.rds"))
s = as.data.frame(cache$summary)
rownames(s) = s$model
ref = s["00-rebuild", ]
printed = as.data.frame(cache$printed_series)
series = as.data.frame(cache$series[cache$series$model == "00-rebuild", ])
series = series[match(printed$year, series$year), ]

test_that("the committed SS3 files are the reference model of the cache", {
    par = readLines(file.path(dir_case, "model-files", "ss3", "00-rebuild", "ss3.par"), n = 1L)
    expect_equal(ref$nll, as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", par)))
    expect_lt(ref$gradient, 1e-3)
    expect_gt(ref$ssb0_se, 0)
})

test_that("the reference model reproduces the printed scale, SSB, F and recruitment", {
    expect_equal(ref$ln_r0, 10.73, tolerance = 0.004)
    expect_equal(ref$ssb0, 1.31e6, tolerance = 0.03)
    expect_true(all(abs(series$ssb - printed$ssb) < 1.96 * printed$ssb_se))
    late = printed$year >= 1970
    expect_lt(mean(abs(series$f_fmsy / printed$f_fmsy - 1)[late]), 0.01)
    expect_lt(max(abs(series$f_fmsy / printed$f_fmsy - 1)[late]), 0.03)
    expect_gt(cor(series$recruits, printed$recruits, use = "pairwise"), 0.95)
})

test_that("the parameters agree with P151 Table 5", {
    t5 = read.csv(file.path(dir_case, "model-files", "reference", "reports", "parameters-scrs151-table5.csv"))
    ours = as.data.frame(cache$par[cache$par$model == "00-rebuild", ])
    # Table 5 repeats the fleet number in the name: Size_DblN_peak_7_BB_...(7)
    key = sub("_[0-9]+_(BB|LL|RR)", "_\\1", t5$parameter)
    i = match(key, ours$label)
    # not the splines (other knots) and not parameters with a prior, whose centre is the printed value
    use = !is.na(i) & !grepl("Spline|top_logit", key) & t5$prior != "Normal"
    z = (ours$value[i] - t5$estimate)[use] / t5$se[use]
    names(z) = key[use]
    expect_length(z, 38L)
    expect_lt(max(abs(z)), 3)
    expect_gt(mean(abs(z) < 2), 0.9)
})

test_that("the sensitivities used their own M and steepness", {
    d = s$nll - ref$nll
    names(d) = s$model
    expect_true(all(abs(d[c("M 0.22", "M 0.26", "M 0.40", "M 0.48", "steepness 0.7", "steepness 0.9")]) > 0.1))
    expect_gt(d["M 0.22"], d["M 0.26"])
    expect_lt(d["M 0.40"], 0)
})

test_that("no jitter run finds a better minimum", {
    j = s[grepl("^jitter", s$model), "nll"]
    expect_length(j, 8L)
    expect_gt(min(j), ref$nll - 0.01)
    expect_gte(sum(abs(j - ref$nll) < 0.01), 4L)
})
