# Needs part C (`301-profiles-mcmc`).
# opal_grid(), opal_jitter() and opal_multistart() (design section 4).

value <- c(1.3, 1.1, 0.9, 0.8, 1)
sd <- c(0.1, 0.2, 0.2, 0.1, 0.4)

test_that("a scenario of a grid is a configuration (section 4)", {
  cfg <- s301_config()
  x <- s301_object(cfg, control = list(iter.max = 150))
  lower <- cfg
  lower$data$catch$value <- lower$data$catch$value / 2
  grid <- s301_quiet(opal_grid(x, list(base = cfg, half = lower),
                               fit_args = list(newton_steps = 5L)))
  expect_identical(grid$summary$model, c("base", "half"))
  full <- s301_q_by_hand(s301_walk()$V, value, sd)
  half <- s301_q_by_hand(s301_walk(catch = c(40, 60, 80, 60, 20) / 2)$V, value, sd)
  expect_gt(abs(full$index - half$index), 0.1)
  expect_equal(grid$summary$objective, c(full$index, half$index), tolerance = 1e-8, scale = 1)
  for (m in grid$models) {
    expect_identical(m[["model"]]$scientific_version, "opal_model_contract_v7")
    expect_equal(m[["control"]]$iter.max, 150)
  }
  expect_identical(grid$models$half[["config"]], lower)
  # x is not changed by the scenarios.
  expect_identical(x[["config"]], cfg)
})

test_that("arguments of opal_update() are refused as a scenario, with the way out (section 4)", {
  x <- s301_object(s301_config())
  error <- expect_error(s301_quiet(
    opal_grid(x, list(a = list(parameters = x[["parameters"]])))))
  expect_match(conditionMessage(error), "opal_config")
})

test_that("a checkpoint is used for its own scenario only", {
  dir <- withr::local_tempdir()
  cfg <- s301_config()
  other <- cfg
  other$data$indices$value[1] <- 1.6
  x <- s301_object(cfg)
  run <- function(scenario) {
    s301_quiet(opal_grid(x, list(a = scenario), directory = dir,
                         fit_args = list(newton_steps = 5L)))
  }
  expect_false(run(cfg)$summary$reused)
  expect_true(run(cfg)$summary$reused)
  again <- run(other)
  expect_false(again$summary$reused)
  expect_equal(again$summary$objective,
               s301_q_by_hand(s301_walk()$V, c(1.6, value[-1]), sd)$index, tolerance = 1e-8,
               scale = 1)
})

test_that("starts are in the order of the vector, inside their own bounds", {
  cfg <- s301_config(estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1)
  set <- function(cfg, p, ...) s301_quiet(parameter_values(cfg, p, ...))
  cfg <- set(cfg, "B0", lower = 650, upper = 670)
  cfg <- set(cfg, "catchability", lower = 0.95, upper = 1.02)
  cfg <- set(cfg, "recruitment_deviation", index = 1:5, lower = -(1:5) / 100, upper = (1:5) / 200)
  x <- s301_object(cfg)
  starts <- opal_jitter(x, n = 30L, scale = 1, seed = 5)
  expect_length(starts, 31L)
  par <- starts$start
  expect_equal(par[["log_B0"]], log(660), tolerance = 1e-12)
  all <- do.call(rbind, starts[-1])
  deviations <- all[, names(par) == "rdev_y"]
  # With a jitter of 1 nearly every draw is beyond the bounds, so both ends are met exactly.
  expect_equal(unname(apply(deviations, 2, min)), -(1:5) / 100, tolerance = 1e-12)
  expect_equal(unname(apply(deviations, 2, max)), (1:5) / 200, tolerance = 1e-12)
  expect_equal(range(all[, names(par) == "log_B0"]), log(c(650, 670)), tolerance = 1e-12)
  expect_equal(range(all[, names(par) == "log_cpue_q"]), log(c(0.95, 1.02)), tolerance = 1e-12)
})

test_that("fits from several starts end in the one optimum", {
  x <- s301_object(s301_config())
  starts <- opal_jitter(x, n = 2L, scale = 1, seed = 3)
  result <- s301_quiet(opal_multistart(x, starts, newton_steps = 5L))
  by_hand <- s301_q_by_hand(s301_walk()$V, value, sd)
  expect_equal(result$table$objective, rep(by_hand$index, 3), tolerance = 1e-8, scale = 1)
  expect_equal(nrow(result$minima), 1L)
  expect_equal(s301_par(result$fit, "log_cpue_q"), by_hand$log_q, tolerance = 1e-7, scale = 1)
  # The start is an argument of the fit and not part of the model.
  expect_identical(s301_target(result$fit), s301_target(x))
})
