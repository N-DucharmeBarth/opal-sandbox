# Models whose min_age in years is not exactly a whole number of steps (#298, branch
# tmp-298-min-age). k-multipliers.R gives min_age as k * dt; here it is typed as years.
#   Rscript --no-init-file min-age-typed.R <library> <out.rds>
# Steps of 1, 2, 3, 4, 6 and 12 months, min_age of 0 to 14 steps; without multipliers and with
# them from index 1, 2 and 3; and some of them as a 0.2.0 model that is imported, with and without
# a verb after it. For each: setup's inputs, messages, objective and gradient, and whether
# the multipliers and their ages are the ones given.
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
multipliers <- c(0.6, 1.5, 1.3)
config <- function(months, min_age, first) {
  dt <- months / 12
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 20, L2 = 80, k = 0.3, A1 = dt, A2 = 5),
                 growth_cv = c(0.1, 0.12), maturity = c(age_50 = 2, age_95 = 4), fecundity = 1,
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = 6 / dt)
  cfg <- quiet(opal_config(data, dt = dt, catch_method = "harvest_rate", biology = bio))
  if (first > 0) cfg$parameters <- rbind(cfg$parameters, opal:::.opal_parameter_rows(
    "growth", "growth_k_multiplier", multipliers, dt, version = "base", index = first + 0:2))
  cfg$settings$value[[which(cfg$settings$setting == "min_age")]] <- min_age * months / 12
  cfg
}
# The same model as 0.2.0 inputs with the right ages, imported.
import <- function(months, min_age, first, edit) {
  source <- quiet(opal_setup(config(months, 1, first)))$inputs
  source$data$min_age <- as.integer(min_age)
  source$data$age_a <- as.integer(min_age + seq_along(source$data$age_a) - 1)
  if (first > 0) source$data$k_mult_ages <- as.integer(min_age + first - 1 + 0:2)
  cfg <- quiet(opal_from_legacy(source$data, list(first_year = 2001, dt = months / 12),
                                source$parameters, source$map))
  if (edit) quiet(parameter_values(cfg, "B0", init = 5000)) else cfg
}
out <- list()
cases <- rbind(
  expand.grid(months = c(1, 2, 3, 4, 6, 12), min_age = c(0, 1, 2, 5, 6, 7, 10, 14), first = 0:3,
              way = "typed", stringsAsFactors = FALSE),
  expand.grid(months = c(1, 2, 3, 4), min_age = c(1, 5, 7, 14), first = 1:2,
              way = c("imported", "imported, edited"), stringsAsFactors = FALSE))
for (i in seq_len(nrow(cases))) {
  k <- cases[i, ]
  out[[paste(names(k), unlist(k), sep = "=", collapse = " ")]] <- tryCatch({
    cfg <- if (k$way == "typed") config(k$months, k$min_age, k$first) else
      import(k$months, k$min_age, k$first, k$way == "imported, edited")
    setup <- quiet(opal_setup(cfg))
    d <- setup$inputs$data
    right <- if (k$first == 0) is.null(d$k_mult_ages) else
      isTRUE(all.equal(as.numeric(d$k_mult_ages), k$min_age + k$first - 1 + 0:2)) &&
        isTRUE(all.equal(exp(as.numeric(setup$inputs$parameters$log_k_mult)), multipliers))
    obj <- quiet(opal_rtmb(opal_obj(setup)))
    list(setup$inputs, setup$messages, obj$fn(obj$par), obj$gr(obj$par), right = right)
  }, error = function(e) list("error", class(e), conditionMessage(e)))
}
stopped <- vapply(out, function(x) identical(x[[1]], "error"), NA)
right <- vapply(out[!stopped], function(x) x$right, NA)
cat(length(out), "cases;", sum(stopped), "stop;", sum(!right), "run with wrong multipliers or ages\n")
print(table(vapply(out[stopped], function(x) substr(x[[3]], 1, 70), "")))
saveRDS(out, args[[2]])
