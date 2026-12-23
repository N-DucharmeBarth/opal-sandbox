# Before-and-after capture for the form registry (#297).
#   Rscript --no-init-file capture.R <library> <source tree of the base> <out.rds>
# <library> holds the installed opal to capture. The test helpers come from the base source
# tree for both captures, so that only the package differs.
args <- commandArgs(trailingOnly = TRUE)
library(opal, lib.loc = args[[1]])
stopifnot(startsWith(normalizePath(system.file(package = "opal")), normalizePath(args[[1]])))
tests <- file.path(args[[2]], "tests", "testthat")
ns <- asNamespace("opal")
env <- new.env(parent = ns)
env$.opal_test_cache <- new.env(parent = emptyenv())
sys.source(file.path(tests, "helper-opal-setup.R"), env)
sys.source(file.path(tests, "helper-io-yft-new-interface.R"), env)
sys.source(file.path(tests, "helper-opal-data.R"), env)
# Assignments only: the test_that() blocks are not run.
source_definitions <- function(file) {
  for (e in parse(file.path(tests, file))) {
    if (is.call(e) && identical(e[[1]], as.name("<-"))) eval(e, env)
  }
}
source_definitions("test-opal-verbs.R")
source_definitions("test-opal-setup-fuzz.R")

out <- list()
# A value with its messages, warnings or error, in order, with their classes.
capture <- function(name, expr) {
  if (!is.null(out[[name]])) stop("two captures are called ", name)
  said <- list()
  note <- function(kind) function(cond) {
    said[[length(said) + 1L]] <<- list(kind, class(cond), conditionMessage(cond))
    if (kind != "error") invokeRestart(if (kind == "message") "muffleMessage" else "muffleWarning")
  }
  value <- tryCatch(withCallingHandlers(expr, message = note("message"), warning = note("warning")),
                    error = function(e) {
                      said[[length(said) + 1L]] <<- list("error", class(e), conditionMessage(e),
                                                         e$problems, e$phase)
                      NULL
                    })
  out[[name]] <<- list(value = value, said = said)
  invisible(value)
}
tables <- function(cfg) if (is.null(cfg)) NULL else unclass(cfg)[setdiff(names(cfg), "data")]
one_setup <- function(name, cfg, objective = FALSE) {
  capture(paste(name, "summary"), utils::capture.output(print(summary(cfg))))
  capture(paste(name, "describe"), ns$.opal_sel_describe(cfg))
  s <- NULL
  capture(paste(name, "setup"), {
    s <- opal_setup(cfg)
    list(s$inputs, s$messages, s$sel_versions, utils::capture.output(print(s)))
  })
  if (objective && !is.null(s)) capture(paste(name, "objective"), {
    obj <- opal_rtmb(opal_obj(s))
    par <- obj$par
    set.seed(297)
    moved <- par + stats::rnorm(length(par), 0, 0.02)
    list(par, obj$fn(par), obj$gr(par), obj$fn(moved), obj$gr(moved))
  })
  invisible(s)
}

# 1. The bundled models and the new interface.
configs <- list()
for (m in c("opal_baseline", "opakapaka", "wcpo_bet", "io_yft")) {
  src <- env$setup_legacy_sources()[[m]]
  configs[[m]] <- capture(paste(m, "config"),
                          opal_from_legacy(src$data, src$calendar, src$parameters, src$map))
}
configs$io_yft_obs <- capture("io_yft_obs config", env$io_yft_part1_direct_config())
configs$io_yft_obs_fuzz <- env$fuzz_base_config("io_yft_obs")
bio <- function(form = "von_bertalanffy", variability = "cv", ...) {
  growth <- c(L1 = 20, L2 = 90, k = 0.25, A1 = 1, A2 = 10, if (form == "richards") c(b = 1.2))
  biology(natural_mortality = 0.3, growth = growth, growth_cv = c(0.1, 0.08),
          maturity = c(length_50 = 50, length_95 = 70), length_weight = c(a = 1e-5, b = 3),
          steepness = 0.8, growth_form = form, growth_variability = variability, ...)
}
small <- env$verb_data()
for (dt in c(1, 0.25)) for (preset in c("default", "legacy")) {
  name <- sprintf("small dt %s %s", dt, preset)
  configs[[name]] <- capture(paste(name, "config"),
                             opal_config(small, dt = dt, catch_method = "harvest_rate",
                                         preset = preset, biology = bio()))
  configs[[paste(name, "bare")]] <- capture(paste(name, "bare config"),
    opal_config(small, dt = dt, catch_method = "harvest_rate", preset = preset))
}
for (gf in c("von_bertalanffy", "richards", "cessation", "gompertz")) for (gv in c("cv", "sd")) {
  name <- paste("biology", gf, gv)
  b <- capture(name, unclass(bio(gf, gv)))
  if (!is.null(b)) configs[[name]] <- capture(paste(name, "config"),
    opal_config(small, dt = 1, catch_method = "harvest_rate", biology = bio(gf, gv)))
}
for (name in names(configs)) {
  out[[paste(name, "tables")]] <- tables(configs[[name]])
  one_setup(name, configs[[name]],
            objective = name %in% c("opal_baseline", "opakapaka", "io_yft", "io_yft_obs") ||
              startsWith(name, "biology"))
}

# 2. form(): every quantity and form, then the same again (a reset), then setup.
quantities <- c("selectivity_length", "selectivity_age", "catchability", "growth",
                "growth_variability", "natural_mortality", "maturity", "fecundity", "weight",
                "spawning_potential", "sex_ratio", "length_weight", "stock_recruit", "survival",
                "movement", "recruitment_distribution", "ageing_error", "retention",
                "discard_mortality", "no_such_quantity")
forms <- c("logistic", "double_normal", "double_richards", "fixed", "cubic_spline",
           "cubic_spline_monotone", "none", "estimated", "analytic", "von_bertalanffy",
           "richards", "cessation", "cv", "sd", "vector", "power", "beverton_holt", "matrix",
           "matrix_at_age", "shares", "normal", "no_such_form")
sweep <- c(names(configs)[startsWith(names(configs), "small")], "opakapaka", "io_yft_obs")
for (name in sweep) for (q in quantities) for (f in forms) {
  if (!startsWith(name, "small") && q %in% quantities[6:20]) next
  id <- paste(name, "form", q, f)
  cfg <- capture(id, form(configs[[name]], q, form = f))
  out[[id]]$value <- tables(cfg)
  if (is.null(cfg)) next
  again <- capture(paste(id, "reset"), form(cfg, q, form = f))
  out[[paste(id, "reset")]]$value <- tables(again)
  one_setup(id, cfg)
}
base <- configs[["small dt 1 default"]]
for (basis in c("age", "length", "bad")) {
  id <- paste("maturity basis", basis)
  out[[id]]$value <- tables(capture(id, form(base, "maturity", form = "vector", basis = basis)))
}
# Growth forms one after another, on a configuration that fits.
g <- base
for (f in c("richards", "cessation", "von_bertalanffy", "cessation", "richards")) {
  g <- suppressMessages(form(g, "growth", form = f))
  for (gv in c("sd", "cv")) one_setup(paste("growth chain", length(out), f, gv),
                                       capture(paste("growth chain cfg", length(out), f, gv),
                                               form(g, "growth_variability", form = gv)))
}

# 3. Slots, values and priors of each selectivity form; the findings of setup's checks.
fleet <- "ll"
slots <- list(
  logistic = c("l50", "l95_minus_l50", "unused_3"),
  double_normal = c("peak", "plateau_fraction", "ascending_width", "descending_width", "start",
                    "end"),
  double_richards = c("ascending_l50", "ascending_l95_minus_l50", "ascending_shape",
                      "descending_offset", "descending_l05_minus_l50", "descending_shape"))
for (q in c("selectivity_length", "selectivity_age")) for (f in names(slots)) {
  cfg <- suppressMessages(form(base, q, fleet, f))
  for (slot in c(slots[[f]], "bad_slot")) {
    for (x in c(-5, 0, 1e-9, 0.5, 1, 3, 20, 55, 65, 75, 200, 1e4)) {
      id <- paste("value", q, f, slot, x)
      new <- capture(id, parameter_values(cfg, "selectivity", quantity = q, version = fleet,
                                          slot = slot, init = x, lower = -Inf, upper = Inf))
      out[[id]]$value <- tables(new)
      if (!is.null(new)) one_setup(id, new)
    }
    id <- paste("prior", q, f, slot)
    new <- capture(id, priors(cfg, "selectivity", quantity = q, version = fleet, slot = slot,
                              prior = "lognormal", par1 = 2, par2 = 0.5))
    out[[id]]$value <- tables(new)
    if (!is.null(new)) one_setup(id, new)
  }
}

# 4. Direct edits: reserved content, row counts, grids, and the fuzz test's 255 cases.
edit <- function(name, cfg, f) one_setup(paste("edit", name), f(cfg))
sel <- function(cfg) which(cfg$parameters$parameter == "selectivity")
for (q in quantities[1:19]) for (f in forms) {
  edit(paste("version", q, f), base, function(cfg) {
    k <- which(cfg$versions$quantity == q)
    if (length(k)) cfg$versions$form[k[1]] <- f else {
      new <- cfg$versions[1, ]
      new$quantity <- q; new$version <- "extra"; new$form <- f
      cfg$versions <- rbind(cfg$versions, new)
      m <- cfg$version_map[1, ]
      m$quantity <- q; m$version <- "extra"
      m$target <- if (q == "recruitment_distribution") "stock" else
        if (q %in% c("ageing_error", "retention", "discard_mortality")) fleet else NA
      cfg$version_map <- rbind(cfg$version_map, m)
    }
    cfg
  })
}
reserved <- c("selectivity_spline_value", "selectivity_spline_knot",
              "selectivity_spline_gradient_low", "selectivity_spline_gradient_high",
              "selectivity_zero_below", "selectivity_zero_above", "selectivity_constant_above",
              "selectivity_scale", "recruitment_share", "ageing_error_bias", "ageing_error_sd",
              "retention", "retention_asymptote", "discard_mortality", "initial_catch",
              "initial_recruitment_offset", "catch_sd", "initial_depletion", "movement",
              "selectivity_at_age", "selectivity_at_length", "no_such_parameter")
for (p in reserved) for (q in c("selectivity_length", "selectivity_age", "ageing_error",
                                "retention", "initial_state", "movement"))
  for (tr in c("none", "log", "logit")) {
    edit(paste("parameter", p, q, tr), base, function(cfg) {
      new <- cfg$parameters[sel(cfg)[1], ]
      new$quantity <- q; new$parameter <- p; new$transform <- tr; new$index <- 1L
      new$prior <- "none"; new$prior_par1 <- new$prior_par2 <- NA_real_
      cfg$parameters <- rbind(cfg$parameters, new)
      cfg
    })
}
edit("slot row missing", base, function(cfg) {
  cfg$parameters <- cfg$parameters[-sel(cfg)[2], ]; cfg })
edit("slot row extra", base, function(cfg) {
  new <- cfg$parameters[sel(cfg)[2], ]; new$index <- 7L
  cfg$parameters <- rbind(cfg$parameters, new); cfg })
edit("no slot rows", base, function(cfg) {
  cfg$parameters <- cfg$parameters[-sel(cfg), ]; cfg })
edit("integer form", base, function(cfg) { cfg$versions$form[1] <- "2"; cfg })
edit("unknown quantity", base, function(cfg) { cfg$versions$quantity[1] <- "zz"; cfg })
for (p in setdiff(unique(base$parameters$parameter), "selectivity")) {
  edit(paste("rows missing", p), base, function(cfg) {
    cfg$parameters <- cfg$parameters[cfg$parameters$parameter != p, ]; cfg })
  edit(paste("index 2", p), base, function(cfg) {
    k <- which(cfg$parameters$parameter == p)[1]
    cfg$parameters$index[k] <- 999L; cfg })
}
for (e in env$fuzz_cases()) one_setup(e$desc, env$fuzz_apply_edit(env$fuzz_base_config(e$model), e))
# The checks of the selectivity rows on an unequal grid, which no configuration writes.
unequal <- c(20, 30, 45, 70, 110)
for (f in names(slots)) capture(paste("unequal grid", f), {
  cfg <- suppressMessages(form(base, "selectivity_length", fleet, f))
  mids <- ns$.opal_grid_mids
  on_unequal <- function(...) unequal
  utils::assignInNamespace(".opal_grid_mids", on_unequal, ns)
  on.exit(utils::assignInNamespace(".opal_grid_mids", mids, ns))
  said <- character()
  ns$.opal_setup_check_selectivity(cfg, function(id, text) said <<- c(said, id, text))
  utils::assignInNamespace(".opal_grid_mids", mids, ns)
  said
})
# Integer codes and option names of the exported functions.
for (x in list(1L, 2, 3L, 4L, 0, "logistic", "double_richards", "cubic_spline", NA, c("cv", "sd"))) {
  capture(paste("sel_length", deparse(x)), sel_length(seq(20, 100, 5), c(0.1, 0.2, 0, 0.1, 0, 0), x))
}
# A list before the fixes of the second review, a function since.
option_codes <- function(x) {
  names <- c("sel_type_f", "sel_basis_f", "distribution")
  if (is.function(x)) sapply(names, x, simplify = FALSE) else x[names]
}
out$option_codes <- option_codes(ns$.opal_option_codes)
out$option_codes_mcmc <- option_codes(opal_globals()$.opal_option_codes)

# 5. Estimates of the stored fits, with and without a configuration.
for (f in c("assessment_example.rds", "io_yft_age_sf_fit.rds", "opaka_quickstart_fit.rds")) {
  fit <- capture(paste("read", f), opal_read(system.file("extdata", f, package = "opal")))
  out[[paste("read", f)]]$value <- NULL
  capture(paste("estimates", f), as.data.frame(opal_estimates(fit)))
  capture(paste("estimates cfg", f), as.data.frame(opal_estimates(fit, cfg = configs$opakapaka)))
  capture(paste("summary", f), utils::capture.output(print(summary(fit))))
}
cache <- env$io_yft_article_cache()
out$cache_names <- names(cache)
s <- suppressWarnings(suppressMessages(opal_setup(configs$opakapaka)))
fit <- suppressWarnings(suppressMessages(opal_fit(opal_obj(s))))
out$fit_objective <- fit$fit$opt[c("par", "objective")]
capture("estimates of a new fit", as.data.frame(opal_estimates(fit)))
capture("estimates of a new fit, cfg", as.data.frame(opal_estimates(fit, cfg = configs$opakapaka)))
capture("summary of a new fit", utils::capture.output(print(summary(fit)))[1:3])
# 6. K multipliers (io_yft) with each growth form: through form(), and by hand (the one
# place where the output changes: they are von Bertalanffy's only).
km <- setting(configs$io_yft, "growth_plus_group", "none")
for (f in c("von_bertalanffy", "richards", "cessation")) {
  id <- paste("K multipliers", f)
  cfg <- capture(id, form(km, "growth", form = f))
  out[[id]]$value <- tables(cfg)
  one_setup(id, cfg, objective = TRUE)
  cfg$parameters <- cfg$parameters[cfg$parameters$parameter != "growth_k_multiplier", ]
  one_setup(paste(id, "removed"), cfg, objective = TRUE)
  cfg$parameters <- rbind(cfg$parameters,
                          km$parameters[km$parameters$parameter == "growth_k_multiplier", ])
  one_setup(paste(id, "by hand"), cfg)
}
cat(length(out), "captures;", sum(vapply(out, function(x) {
  is.list(x) && length(x[["said"]]) > 0L && identical(x$said[[length(x$said)]][[1]], "error")
}, NA)), "end in an error\n")
saveRDS(out, args[[3]])
