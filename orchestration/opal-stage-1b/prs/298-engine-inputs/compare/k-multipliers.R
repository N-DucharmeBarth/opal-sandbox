# Captures of models with K multipliers (#298), for ../../297-form-registry/compare/compare.R.
#   Rscript --no-init-file k-multipliers.R <library> <out.rds>
# Setup's inputs and messages, the objective and the gradient, for min_age of 0, 1 and 2
# steps, dt of 1 and 1/4, multipliers from index 1, 2 and 3, and both plus groups; and with
# dt = 1/12 for a min_age of 1 to 14 steps, some of which are whole only but for rounding.
args <- commandArgs(trailingOnly = TRUE)
library(opal, lib.loc = args[[1]])
stopifnot(startsWith(normalizePath(system.file(package = "opal")), normalizePath(args[[1]])))
quiet <- function(x) suppressMessages(suppressWarnings(x))
edges <- seq(10, 100, by = 10)
years <- 2001:2005
comps <- do.call(rbind, lapply(years, function(y) data.frame(
  fleet = "a", type = "length", year = y, month = 1L, bin_lower = edges[-10], bin_upper = edges[-1],
  count = c(1, 4, 9, 16, 20, 14, 8, 3, 1))))
data <- quiet(opal_data(
  fleets = data.frame(fleet = "a", type = "fishery", units = "t"),
  catch = data.frame(fleet = "a", year = years, month = 1L, value = 100, units = "t"),
  indices = data.frame(index = "cpue", fleet = "a", year = years, month = 6L,
                       value = seq(1.2, 0.8, length.out = 5), sd_log = 0.2),
  compositions = comps))
config <- function(dt, min_age, first, plus_group) {
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 20, L2 = 80, k = 0.3, A1 = dt, A2 = 5),
                 growth_cv = c(0.1, 0.12), maturity = c(age_50 = 2, age_95 = 4), fecundity = 1,
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = 6 / dt)
  cfg <- quiet(opal_config(data, dt = dt, catch_method = "harvest_rate", biology = bio))
  cfg$parameters <- rbind(cfg$parameters, opal:::.opal_parameter_rows(
    "growth", "growth_k_multiplier", c(0.9, 1.1, 1.2), dt, version = "base", index = first + 0:2))
  cfg$settings$value[[which(cfg$settings$setting == "min_age")]] <- min_age * dt
  quiet(setting(cfg, "growth_plus_group", plus_group))
}
out <- list()
cases <- expand.grid(dt = c(1, 1 / 4), min_age = 0:2, first = 1:3,
                     plus_group = c("none", "ss3_approximation"), stringsAsFactors = FALSE)
cases <- rbind(cases, expand.grid(dt = 1 / 12, min_age = 1:14, first = 1:3, plus_group = "none",
                                  stringsAsFactors = FALSE))
for (i in seq_len(nrow(cases))) {
  k <- cases[i, ]
  name <- paste(names(k), format(unlist(k)), sep = "=", collapse = " ")
  value <- tryCatch({
    setup <- quiet(opal_setup(config(k$dt, k$min_age, k$first, k$plus_group)))
    obj <- quiet(opal_rtmb(opal_obj(setup)))
    list(setup$inputs, setup$messages, obj$fn(obj$par), obj$gr(obj$par))
  }, error = function(e) list("error", class(e), conditionMessage(e)))
  out[[name]] <- value
}
stopped <- Filter(function(x) identical(x[[1]], "error"), out)
cat(length(out), "cases; those that stop:\n")
print(table(vapply(stopped, `[[`, "", 3)))
saveRDS(out, args[[2]])
