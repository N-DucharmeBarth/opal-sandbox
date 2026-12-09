# Tests for check_opal_contract() (shared/ss3-to-opal/opal-contract.R): a
# stored fit must carry the v6 model contract of opal 0.2.0.

library(testthat)

proj_dir = this.path::this.proj()
source(file.path(proj_dir, "shared", "ss3-to-opal", "opal-contract.R"))

test_that("a v6 fit passes", {
    x = list(model = list(scientific_version = "opal_model_contract_v6"))
    expect_true(check_opal_contract(x, path = "fit.rds"))
})

test_that("a v5 fit errors with a refit message naming the file", {
    x = list(model = list(scientific_version = "opal_model_contract_v5"))
    expect_error(check_opal_contract(x, path = "old-fit.rds"),
        "old-fit.rds.*opal_model_contract_v5.*opal_model_contract_v6.*Refit")
})

test_that("a fit without a recorded contract errors", {
    expect_error(check_opal_contract(list(), path = "x.rds"), "no contract recorded")
    expect_error(check_opal_contract(list(model = list(scientific_version = NA_character_))),
        "no contract recorded")
})

test_that("strict = FALSE warns and returns FALSE", {
    x = list(model = list(scientific_version = "opal_model_contract_v5"))
    expect_warning(res <- check_opal_contract(x, strict = FALSE), "opal_model_contract_v5")
    expect_false(res)
})

test_that("the expected contract matches the installed opal", {
    skip_if_not_installed("opal")
    skip_if(!exists(".opal_model_scientific_version", envir = asNamespace("opal")))
    expect_identical(opal_contract_expected,
        get(".opal_model_scientific_version", envir = asNamespace("opal")))
})
