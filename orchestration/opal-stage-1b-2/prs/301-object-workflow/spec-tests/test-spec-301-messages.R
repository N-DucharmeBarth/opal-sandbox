# Needs part D (`301-messages`).
# Topic 13: the messages of the new engine (design section 7). Each is given when it is true, not
# given when it is false, and the engine "0.2.0" says what it says today.

s301_setup_said <- function(cfg, id, engine = "event_walk") {
  s301_said(opal_setup(cfg, engine = engine), id)
}

# The small model with length or weight samples of fishery "a" on the bins of the model: 10 bins
# of 10 cm from 10 (weight: 5 bins of 1 kg from 0).
s301_samples <- function(years = 2001:2005, count = rep(1, 10), type = "length", preset = "default",
                         catch = c(40, 60, 80, 60, 20), bins = 10 * 1:10, width = 10, ...) {
  years_all <- 2000L + seq_along(catch)
  data <- opal_data(
    fleets = data.frame(fleet = c("a", "srv"), type = c("fishery", "survey"),
                        units = c("numbers", NA)),
    catch = data.frame(fleet = "a", year = years_all, value = catch, units = "numbers"),
    indices = data.frame(index = "cpue", fleet = "srv", year = 2001:2005,
                         value = c(1.3, 1.1, 0.9, 0.8, 1), sd_log = 0.1),
    compositions = data.frame(fleet = "a", type = type, year = rep(years, each = length(bins)),
                              bin_lower = bins, bin_upper = bins + width,
                              count = rep(count, length(years))))
  bio <- biology(
    natural_mortality = -log(c(0.8, 0.5, 0.6)),
    growth = c(L1 = 20, L2 = 80, k = 0.3, A1 = 1, A2 = 3),
    growth_cv = 0.1, maturity = 1, fecundity = c(0, 2, 5), weight = c(1, 3, 4),
    length_weight = c(a = 1e-5, b = 3), steepness = 0.75, sigma_r = 0.6, n_age = 3)
  s301_quiet({
    cfg <- opal_config(data, dt = 1, catch_method = "harvest_rate", biology = bio, preset = preset,
                       first_year = 2001, last_year = max(years_all),
                       length_bins = c(start = 10, width = 10, count = 10))
    cfg <- form(cfg, "selectivity_age", form = "logistic")
    weights(cfg, paste0(type, "_composition"), "a", ...)
  })
}

test_that("a youngest class that spawns is named with its share (R23)", {
  spawn <- function(first) {
    cfg <- s301_config()
    row <- which(cfg$parameters$parameter == "fecundity")[1]
    cfg$parameters$init[row] <- first
    cfg
  }
  # Fecundity 1, 2, 5: 1 / (1 + 6.6) = 13.2% of the spawning output of the unfished stock.
  text <- s301_setup_said(spawn(1), "setup_spawning_youngest")
  expect_length(text, 1L)
  expect_match(text, "13(\\.[0-9]+)? ?%")
  # The limit is 0.1%: 0.007 / 6.607 = 0.106%, 0.006 / 6.606 = 0.091%.
  expect_length(s301_setup_said(spawn(0.007), "setup_spawning_youngest"), 1L)
  expect_length(s301_setup_said(spawn(0.006), "setup_spawning_youngest"), 0L)
  expect_length(s301_setup_said(spawn(1), "setup_spawning_youngest", "0.2.0"), 0L)
  # Under the legacy preset the class spawns, as in 0.2.0.
  legacy <- s301_config(preset = "legacy")
  legacy$parameters$init[which(legacy$parameters$parameter == "fecundity")[1]] <- 1
  expect_length(s301_setup_said(legacy, "setup_spawning_youngest"), 0L)
})

test_that("a stock in which only the youngest class spawns is refused (R23)", {
  cfg <- s301_config()
  cfg$parameters$init[cfg$parameters$parameter == "fecundity"] <- c(5, 0, 0)
  expect_error(s301_setup(cfg), class = "opal_setup_spawning_youngest_only")
  expect_length(s301_setup_said(cfg, "setup_spawning_youngest_only", "0.2.0"), 0L)
  expect_no_error(s301_setup(s301_config()))
})

test_that("samples in steps without catch are named (R18)", {
  # No catch in 2003, and a sample in every year.
  cfg <- s301_samples(catch = c(40, 60, 0, 60, 20), form = "catch_weighted")
  text <- s301_setup_said(cfg, "setup_composition_snapshot")
  expect_length(text, 1L)
  expect_match(text, "1 length composition sample of 'a'", fixed = TRUE)
  expect_length(s301_setup_said(s301_samples(form = "catch_weighted"),
                                "setup_composition_snapshot"), 0L)
  # The old engine compares them with a flat composition and says that.
  expect_length(s301_setup_said(cfg, "setup_composition_snapshot", "0.2.0"), 0L)
  expect_length(s301_setup_said(cfg, "composition_no_catch", "0.2.0"), 1L)
  expect_length(s301_setup_said(cfg, "composition_no_catch"), 0L)
})

test_that("samples without fish in the size range are named (CONFIG-SPEC 5.10)", {
  # All the fish are in the bins from 10 to 30, the range starts at 50.
  low <- c(5, 3, rep(0, 8))
  cfg <- s301_samples(count = low, tails = "truncate", min_size = 50)
  expect_length(s301_setup_said(cfg, "setup_composition_outside"), 1L)
  # One fish at 50 is enough.
  inside <- s301_samples(count = replace(low, 5, 1), tails = "truncate", min_size = 50)
  expect_length(s301_setup_said(inside, "setup_composition_outside"), 0L)
  expect_length(s301_setup_said(cfg, "setup_composition_outside", "0.2.0"), 0L)
})

test_that("empty bins of a Dirichlet are named with their number (R54)", {
  # Bins 3 and 7 are empty in each of five samples: 10.
  count <- replace(rep(4, 10), c(3, 7), 0)
  cfg <- s301_samples(count = count, distribution = "dirichlet", add_to_comp = 0.01)
  text <- s301_setup_said(cfg, "setup_dirichlet_empty")
  expect_length(text, 1L)
  expect_match(text, "10 in the length samples of 'a'", fixed = TRUE)
  full <- s301_samples(count = rep(4, 10), distribution = "dirichlet", add_to_comp = 0.01)
  expect_length(s301_setup_said(full, "setup_dirichlet_empty"), 0L)
  # The same bins under a multinomial are no problem.
  other <- s301_samples(count = count, distribution = "multinomial")
  expect_length(s301_setup_said(other, "setup_dirichlet_empty"), 0L)
  expect_length(s301_setup_said(cfg, "setup_dirichlet_empty", "0.2.0"), 0L)
})

test_that("truncated tails are a problem of the legacy rule only (CONFIG-SPEC 5.10)", {
  outside <- function(preset) {
    s301_samples(preset = preset, tails = "truncate", min_size = 40, distribution = "multinomial")
  }
  # The new engine drops the fish on both sides under the default preset.
  expect_length(s301_setup_said(outside("default"), "setup_truncate_tails"), 0L)
  expect_length(s301_setup_said(outside("legacy"), "setup_truncate_tails"), 1L)
  expect_length(s301_setup_said(outside("default"), "setup_truncate_tails", "0.2.0"), 1L)
  expect_length(s301_setup_said(outside("legacy"), "setup_truncate_tails", "0.2.0"), 1L)
  # No fish outside the range: nothing to say.
  none <- s301_samples(count = c(0, 0, 0, rep(1, 7)), preset = "legacy", tails = "truncate",
                       min_size = 40, distribution = "multinomial")
  expect_length(s301_setup_said(none, "setup_truncate_tails"), 0L)
})

test_that("different priors on one shared value are refused, with both named (R57)", {
  shared <- function(sd) {
    cfg <- s301_config(estimate = c("catchability", "recruitment_deviation"), rec_lambda = 1)
    row <- which(cfg$parameters$parameter == "recruitment_deviation")[1:2]
    cfg$parameters$share[row] <- "first_two"
    cfg$parameters$prior[row] <- "normal"
    cfg$parameters$prior_par1[row] <- 0
    cfg$parameters$prior_par2[row] <- sd
    cfg
  }
  error <- expect_error(s301_setup(shared(c(0.41, 0.73))), class = "opal_setup_share_conflict")
  text <- conditionMessage(error)
  expect_match(text, "first_two", fixed = TRUE)
  expect_match(text, "0.41", fixed = TRUE)
  expect_match(text, "0.73", fixed = TRUE)
  expect_no_error(s301_setup(shared(c(0.41, 0.41))))
  # 0.2.0 counts each of them and does not stop.
  expect_length(s301_setup_said(shared(c(0.41, 0.73)), "setup_share_conflict", "0.2.0"), 0L)
})

test_that("a prior on deviations that are random is refused by the default preset (section 7)", {
  random <- function(preset, prior = TRUE) {
    cfg <- s301_random(s301_config(estimate = c("catchability", "recruitment_deviation"),
                                   rec_lambda = 1, preset = preset))
    row <- cfg$parameters$parameter == "recruitment_deviation"
    if (prior) {
      cfg$parameters$prior[row] <- "normal"
      cfg$parameters$prior_par1[row] <- 0
      cfg$parameters$prior_par2[row] <- 1
    }
    cfg
  }
  expect_error(s301_setup(random("default")), class = "opal_setup_prior_random")
  expect_no_error(s301_setup(random("default", prior = FALSE)))
  # Penalised deviations with a prior are not random.
  penalised <- random("default")
  penalised$parameters$random <- FALSE
  expect_no_error(s301_setup(penalised))
  # Legacy: it stays a model that can be fitted.
  expect_no_error(s301_setup(random("legacy")))
  expect_no_error(s301_fit(random("legacy"), newton_steps = 0L))
  expect_length(s301_setup_said(random("default"), "setup_prior_random", "0.2.0"), 0L)
})

test_that("an import with creep and rows out of time order says so (section 7)", {
  import <- function(creep, turned) {
    i <- opaka_quickstart_inputs()
    i$parameters$cpue_creep[1] <- creep
    if (turned) {
      rows <- which(i$data$cpue_data$index == 1)[1:2]
      i$data$cpue_data[rows, ] <- i$data$cpue_data[rev(rows), ]
    }
    s301_said(opal_from_legacy(i$data, list(first_year = 1949, dt = 1), i$parameters, i$map),
              "legacy_creep_order")
  }
  expect_length(import(0.01, TRUE), 1L)
  expect_match(import(0.01, TRUE), "index_1", fixed = TRUE)
  expect_length(import(0.01, FALSE), 0L)
  # Without creep the order of the rows has no effect.
  expect_length(import(0, TRUE), 0L)
})

test_that("weight samples that are not used need no length-weight relationship (section 7)", {
  bare <- function(use) {
    cfg <- s301_samples(type = "weight", bins = 0:4, width = 1, count = rep(1, 5), use = use)
    # The quantity goes from every table: no version asks for its rows.
    for (table in c("versions", "version_map", "parameters")) {
      rows <- cfg[[table]]$quantity != "length_weight"
      cfg[[table]] <- cfg[[table]][rows, ]
      row.names(cfg[[table]]) <- NULL
    }
    cfg
  }
  expect_no_error(s301_setup(bare(FALSE)))
  # In use they do: the bins are in weight.
  expect_error(s301_setup(bare(TRUE)))
})

test_that("no text about a new object advises a call that it refuses (section 7)", {
  # B0 and one deviation are held at bounds, the deviations have a bias adjustment.
  cfg <- s301_config(estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1)
  cfg <- s301_quiet(parameter_values(cfg, "B0", upper = 600, init = 500))
  file <- withr::local_tempfile(fileext = ".rds")
  text <- s301_conditions({
    fit <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")))
    fit <- opal_check(fit)
    message(paste(utils::capture.output(print(fit)), collapse = "\n"))
    message(paste(utils::capture.output(print(summary(fit))), collapse = "\n"))
    message(paste(utils::capture.output(print(opal_compare(fit, fit))), collapse = "\n"))
    opal_estimates(fit)
    opal_save(fit, file)
    opal_read(file, rebuild = TRUE)
  })
  # It ran to its end: no error among them, and the bound is mentioned.
  expect_false(any(grepl("\\berror\\b", text$all)))
  expect_true(any(grepl("bound", text$text)))
  for (call in c("opal_catchability(", "opal_bias_adjust(", "opal_set_prior_lambda(",
                 "opal_par_index(", "get_par_table(", "get_cor_pairs(", "opal_project(",
                 "opal_osa(", "opal_msy(", "opal_posterior(", "update_opal_fit(")) {
    expect_false(any(grepl(call, text$text, fixed = TRUE)), info = call)
  }
  # opal_update() takes none of these for a new object (R6).
  advice <- paste("opal_update\\([^)]*\\b(data|parameters|map|bounds|random|priors|lambdas)\\b *=")
  expect_false(any(grepl(advice, text$text)))
})

test_that("a summary names the forms, and a comparison the forms that differ (#384)", {
  cfg <- s301_config()
  one <- s301_quiet(opal_check(s301_fit(cfg)))
  expect_match(paste(utils::capture.output(print(summary(one))), collapse = "\n"), "logistic",
               fixed = TRUE)
  other <- s301_quiet(form(cfg, "selectivity_age", form = "double_normal"))
  row <- other$parameters$parameter == "selectivity"
  other$parameters$estimate[row] <- FALSE
  other$parameters$prior[row] <- "none"
  other$parameters$prior_par1[row] <- other$parameters$prior_par2[row] <- NA_real_
  two <- s301_quiet(opal_check(s301_fit(other)))
  out <- NULL
  said <- s301_conditions(out <- utils::capture.output(print(opal_compare(one, two))))
  text <- paste(c(out, said$text), collapse = "\n")
  expect_match(text, "logistic", fixed = TRUE)
  expect_match(text, "double_normal", fixed = TRUE)
})

test_that("the mortality given and the one a class gets differ in the text (section 7)", {
  # M is 0.4 at every length. Length in age class 1 is normal with mean L1 and SD 0.1 * L1, and
  # the bins start at 10. For a share x on the bins, 10 lies z(x) SDs above the mean.
  config <- function(share, preset = "legacy") {
    L1 <- 10 / (1 + 0.1 * stats::qnorm(share, lower.tail = FALSE))
    data <- opal_data(
      fleets = data.frame(fleet = c("a", "srv"), type = c("fishery", "survey"),
                          units = c("numbers", NA)),
      catch = data.frame(fleet = "a", year = 2001:2005, value = 1, units = "numbers"),
      indices = data.frame(index = "cpue", fleet = "srv", year = 2001:2005, value = 1,
                           sd_log = 0.1))
    bio <- biology(
      natural_mortality = data.frame(length = c(1, 200), value = 0.4),
      growth = c(L1 = L1, L2 = 80, k = 0.3, A1 = 1, A2 = 3), growth_cv = 0.1, maturity = 1,
      fecundity = c(0, 2, 5), weight = c(1, 3, 4), length_weight = c(a = 1e-5, b = 3),
      steepness = 0.75, n_age = 3)
    s301_quiet(form(
      opal_config(data, dt = 1, catch_method = "harvest_rate", biology = bio, preset = preset,
                  length_bins = c(start = 10, width = 10, count = 10)),
      "selectivity_age", form = "logistic"))
  }
  text <- s301_setup_said(config(0.9e-9), "setup_mortality_length_bins")
  expect_length(text, 1L)
  numbers <- as.numeric(regmatches(text, gregexpr("[0-9]+(\\.[0-9]+)?", text))[[1]])
  # The key divides the share by itself plus 1e-12 (ENGINE-SPEC 13.2), so the class gets
  # 0.4 * 0.9 / 0.901 = 0.39956. With three digits that reads 0.4, the value given.
  expect_true(0.4 %in% numbers)
  expect_true(any(abs(numbers - 0.4 * 0.9 / 0.901) < 1e-4))
  # Just above the limit nothing is said. The default preset stops below it.
  expect_length(s301_setup_said(config(1.1e-9), "setup_mortality_length_bins"), 0L)
  expect_error(s301_setup(config(0.9e-9, "default")),
               class = "opal_setup_mortality_length_bins")
  expect_no_error(s301_setup(config(1.1e-9, "default")))
})
