# Prototype 05: continuous fishing mortality behind the removal's interface.
# A SKETCH, NOT CODE FOR OPAL.
#
# Question: DESIGN stage 10 is catch over an interval with fishing and natural mortality
# acting together (the Baranov catch equation), F solved from the known catch. The new engine
# (opal 001a894f) has one catch method, behind an interface that already lets a method own
# an interval. Is that interface enough: for the solve on the tape, for samples of the catch
# with selectivity at length (R58), for a cap, for the report of catch not taken?
#
# Method: opal's configuration (catch_method = "continuous"), opal's builder and opal's
# engine. One function is written, `continuous_removal()`, and one line of opal is edited in
# memory so that the engine finds it. See README.md.
#
# Run: Rscript --no-init-file run.R        (about 15 seconds)

lib <- "/opt/lib301merge"                  # the library that holds opal at 001a894f
suppressPackageStartupMessages({
  library(RTMB)
  library(opal, lib.loc = lib)
})
ns <- asNamespace("opal")
quiet <- function(x) suppressMessages(suppressWarnings(x))
results <- list()
check <- function(name, ok, value = NA_real_) {
  results[[length(results) + 1L]] <<- data.frame(check = name, value = value, passed = isTRUE(ok))
  cat(sprintf("%-84s %-11s %s\n", name, format(signif(value, 4)), if (isTRUE(ok)) "ok" else "FAILED"))
  if (!isTRUE(ok)) stop("check failed: ", name, call. = FALSE)
}

# 1. A small model ----------------------------------------------------------------------

base_config <- function(catch_method, years = 2001:2012, fleets = c("a", "b"), n_age = 8) {
  edges <- seq(10, 100, by = 10)
  n <- length(edges) - 1L
  comps <- do.call(rbind, lapply(fleets, function(f) do.call(rbind, lapply(years, function(y) {
    data.frame(fleet = f, type = "length", year = y, month = NA_integer_,
               bin_lower = edges[-n - 1L], bin_upper = edges[-1L],
               count = c(1, 4, 9, 16, 20, 14, 8, 3, 1) + (y %% 3))
  }))))
  d <- quiet(opal_data(
    fleets = data.frame(fleet = fleets, type = "fishery", units = "t"),
    catch = data.frame(fleet = rep(fleets, each = length(years)), year = years,
                       month = NA_integer_, value = 100, units = "t"),
    indices = data.frame(index = "cpue", fleet = fleets[1], year = years, month = 6L,
                         value = seq(1.2, 0.8, length.out = length(years)), sd_log = 0.2),
    compositions = comps))
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 20, L2 = 80, k = 0.3, A1 = 1, A2 = 5),
                 growth_cv = c(0.1, 0.12), maturity = c(age_50 = 2, age_95 = 4), fecundity = 1,
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8, n_age = n_age)
  quiet(opal_config(d, dt = 1, catch_method = catch_method, biology = bio))
}

# opal's configuration and builder already write the model: a removal that owns the step
# from 0 to 1, natural mortality left to it, and samples of the catch.
x <- quiet(ns$.opal_engine_inputs(base_config("continuous")))
cat("The events of step 1, as opal's builder makes them for catch_method \"continuous\":\n")
print(x$events[x$events$step == 1, c("event", "fraction", "fraction_end", "kind", "ref", "fished")],
      row.names = FALSE)
cat("accumulators of step 1:\n")
print(x$accumulators[1:2, ], row.names = FALSE)

# 2. The catch method -----------------------------------------------------------------------

# Catch over an interval, with the arguments and the value of a catch method of opal
# (R/engine-removal.R:14-29). With M the natural mortality over the interval and s the
# selectivity of fleet r:
#   Z = M + sum_r F[r] s[r]
#   catch[r] = F[r] sum(N w[r] s[r] g(Z)),   g(Z) = (1 - exp(-Z)) / Z
#   N after = N exp(-Z)
# F is solved from the catches by Newton's method on log F, with a fixed number of steps of
# limited length (the tape cannot test for convergence), from the start value that takes
# the catch at mid-interval. A cap keeps the largest F at age below `f_limit`; it is opal's
# cap of the harvest rate in the same smooth form, one factor for the event.
continuous_removal <- function(N, catch, in_weight, selectivity, selected_weight,
                               mortality_in_interval, options) {
  if (is.null(mortality_in_interval)) {
    stop("internal: continuous F takes the catch over an interval.", call. = FALSE)
  }
  "c" <- ADoverload("c")
  "[<-" <- ADoverload("[<-")
  n <- length(catch)
  M <- mortality_in_interval
  steps <- options$f_newton_steps %||% 6L
  f_limit <- options$f_limit %||% 4
  # What a unit of F takes of each age: selectivity, times weight for a catch in weight.
  taken_by <- lapply(seq_len(n), function(r) {
    if (in_weight[r]) selected_weight[[r]] else selectivity[[r]]
  })
  g <- function(Z) (1 - exp(-Z)) / Z
  # Its derivative, written so that no digits are lost at a small Z.
  dg <- function(Z) (exp(-Z) * (1 + Z) - 1) / (Z * Z)
  total <- function(F) M + Reduce(`+`, Map(function(F, s) F * s, F, selectivity))
  predicted <- function(F, Z) lapply(seq_len(n), function(r) F[[r]] * sum(N * (taken_by[[r]] * g(Z))))

  # Start: the catch taken at mid-interval.
  F <- lapply(seq_len(n), function(r) catch[r] / (sum(N * (taken_by[[r]] * exp(-M / 2))) + 1e-6))
  for (i in seq_len(steps)) {
    Z <- total(F)
    C <- predicted(F, Z)
    h <- do.call(c, lapply(seq_len(n), function(r) log(C[[r]] + 1e-12) - log(catch[r])))
    # d log catch[r] / d log F[q].
    J <- do.call(c, lapply(seq_len(n), function(q) lapply(seq_len(n), function(r) {
      (r == q) + F[[q]] * F[[r]] * sum(N * (taken_by[[r]] * selectivity[[q]] * dg(Z))) /
        (C[[r]] + 1e-12)
    })))
    J <- do.call(c, J)
    dim(J) <- c(n, n)
    dim(h) <- c(n, 1L)
    step <- -RTMB::solve(J, h)[, 1L]
    # At most a factor of exp(2) per step: an impossible catch has no solution.
    step <- 2 * tanh(step / 2)
    F <- lapply(seq_len(n), function(r) F[[r]] * exp(step[r]))
  }
  # The cap: one factor on every F of the event.
  f_at_age <- Reduce(`+`, Map(function(F, s) F * s, F, selectivity))
  f_max <- max(f_at_age)
  cap <- 1 / (1 + options$cap_eps * logspace_add((f_max / f_limit - 1) / options$cap_eps, 0))
  F <- lapply(F, function(F) F * cap)
  Z <- total(F)
  C <- predicted(F, Z)
  # A penalty on the catch that is left, 0 when the catch is taken.
  left <- do.call(c, lapply(seq_len(n), function(r) log(catch[r]) - log(C[[r]] + 1e-12)))
  list(numbers = N * exp(-Z),
       catch_at_age = lapply(seq_len(n), function(r) N * (F[[r]] * selectivity[[r]] * g(Z))),
       # Before selectivity (R58): the likelihood applies the curve at length within an age.
       available = lapply(seq_len(n), function(r) N * (F[[r]] * g(Z))),
       catch = do.call(c, C), harvest_rate = do.call(c, F), cap = cap,
       penalty = sum(left * left) / options$catch_penalty_eps)
}
environment(continuous_removal) <- ns

# The one edit to opal: the engine's list of catch methods gets the new one
# (R/engine-removal.R:30-34).
with_new <- new.env(parent = ns)
with_new$continuous_removal <- continuous_removal
unlockBinding(".opal_removal_method", ns)
assign(".opal_removal_method", eval(quote(function(name) {
  switch(name,
    harvest_rate = .opal_harvest_rate_removal,
    continuous = continuous_removal,
    stop("internal: the engine has no catch method \"", name, "\".", call. = FALSE))
}), with_new), ns)
lockBinding(".opal_removal_method", ns)

value <- function(x, p = x$parameters) ns$.opal_engine(p, x, keep_history = TRUE)

# 3. Checks -------------------------------------------------------------------------------

w <- value(x)
r <- x$removals

# 3.1 The catch is taken.
d <- max(abs(w$catch / r$catch - 1))
check("the catch of every fleet and year is taken (6 Newton steps): largest relative error", d < 1e-10, d)
cat(sprintf("  F of fleet a and b in year 1: %.5f %.5f; in year 12: %.5f %.5f\n",
            w$harvest_rate[1], w$harvest_rate[2], w$harvest_rate[23], w$harvest_rate[24]))
by_steps <- sapply(1:6, function(k) {
  y <- x
  y$options$f_newton_steps <- k
  max(abs(value(y)$catch / r$catch - 1))
})
cat("  largest relative error of the catch by the number of Newton steps:",
    paste(signif(by_steps, 2), collapse = "  "), "\n")

# 3.2 F of year 1 by hand: two equations solved in base R from the numbers at the start.
N1 <- w$numbers[, 1, 1]
sel <- lapply(r$selectivity[1:2], function(s) w$selectivity[[1]][[s]])
selw <- lapply(r$selectivity[1:2], function(s) w$selected_weight[[1]][[s]])
M <- w$biology[[1]]$natural_mortality
miss <- function(logF) {
  Z <- M + exp(logF[1]) * sel[[1]] + exp(logF[2]) * sel[[2]]
  sapply(1:2, function(k) exp(logF[k]) * sum(N1 * selw[[k]] * (1 - exp(-Z)) / Z) - 100)
}
# Newton's method with a Jacobian by differences, 30 steps.
hand <- list(par = log(c(0.1, 0.1)))
for (i in 1:30) {
  J <- sapply(1:2, function(k) {
    e <- replace(c(0, 0), k, 1e-7)
    (miss(hand$par + e) - miss(hand$par - e)) / 2e-7
  })
  hand$par <- hand$par - solve(J, miss(hand$par))
}
stopifnot(max(abs(miss(hand$par))) < 1e-9)
d <- max(abs(exp(hand$par) / w$harvest_rate[1:2] - 1))
check("F of both fleets in year 1 against the two catch equations solved in base R", d < 1e-6, d)

# 3.3 The fish of year 1 are all accounted for: start = end + catch + natural deaths.
Z <- M + w$harvest_rate[1] * sel[[1]] + w$harvest_rate[2] * sel[[2]]
deaths <- N1 * M / Z * (1 - exp(-Z))
caught <- w$catch_at_age[[1]][, 1] + w$catch_at_age[[2]][, 1]
end <- N1 * exp(-Z)
d <- max(abs((end + caught + deaths) / N1 - 1))
check("numbers at the start of year 1 = survivors + catch + natural deaths, by age", d < 1e-12, d)
d <- max(abs(w$numbers[2:8, 1, 2] / c(end[1:6], end[7] + end[8]) - 1))
check("  and the survivors, one year older, are the numbers of year 2", d < 1e-12, d)

# 3.4 The unfished stock gets the same natural mortality from the walk (the removal owns the
# interval for the fished numbers only).
harvest <- quiet(ns$.opal_engine_inputs(base_config("harvest_rate")))
wh <- value(harvest)
d <- max(abs(w$numbers_unfished / wh$numbers_unfished - 1))
check("unfished numbers are those of the harvest-rate model", d < 1e-12, d)
cat(sprintf("  spawning output at the end: %.1f with continuous F, %.1f with the catch at the start of the year\n",
            w$spawning_output[13], wh$spawning_output[13]))

# 3.5 Samples of the catch with selectivity at length (R58). The method returns `available`,
# the catch at age before selectivity, and opal's likelihood applies the curve at length.
# The fish at length then add up to the catch in numbers, and their mean length by hand:
bins <- x$length_bins
key <- w$biology[[1]]$key
curve <- w$selectivity_at_length[[r$selectivity[1]]]
check("fleet a keeps its curve at length within an age (R58)", !is.null(curve), 1)
g <- (1 - exp(-Z)) / Z
at_length <- as.vector(key %*% (N1 * w$harvest_rate[1] * g)) * curve
d <- abs(sum(at_length) / sum(w$catch_at_age[[1]]) - 1)
check("  catch at length of fleet a, summed, is its catch at age, summed", d < 1e-12, d)
p <- ns$.opal_composition_expected(x$composition_records, w, x)[[1]]$p
a <- x$composition_records$constant[1]
d <- max(abs(p - (at_length / sum(at_length) + a) / (1 + length(p) * a)))
check("  expected proportions at length of opal's likelihood against those by hand", d < 1e-12, d)

# 3.6 The gradient through the solve.
obj <- RTMB::MakeADFun(function(p) ns$.opal_engine_objective(p, x), x$parameters, map = x$map,
                       silent = TRUE)
grad <- obj$gr(obj$par)
h <- 1e-5
fd <- vapply(seq_along(obj$par), function(i) {
  up <- down <- obj$par
  up[i] <- up[i] + h
  down[i] <- down[i] - h
  (obj$fn(up) - obj$fn(down)) / (2 * h)
}, 1)
d <- max(abs(grad - fd) / (1 + abs(fd)))
check(sprintf("gradient on the tape against central differences (%d parameters)", length(grad)),
      d < 1e-6, d)
fit <- nlminb(obj$par, obj$fn, obj$gr, control = list(iter.max = 500, eval.max = 1000))
check("nlminb() runs on the model and lowers the objective", fit$convergence %in% 0:1 &&
        fit$objective < obj$fn(obj$par), fit$objective)

# 3.7 A catch that the stock does not hold: the cap acts, nothing is NaN, and opal's report
# of catch not taken names the year.
big <- x
big$removals$catch[9] <- 5e4
wb <- value(big)
check("impossible catch in year 5: every number is finite", all(is.finite(wb$numbers)) &&
        is.finite(wb$penalty), wb$penalty)
f_max <- max(wb$harvest_rate[9] * sel[[1]] + wb$harvest_rate[10] * sel[[2]])
check("  the largest F at age of that year is at the limit (4)", abs(f_max - 4) < 0.02, f_max)
not_taken <- ns$.opal_catch_not_taken(wb, big)
print(not_taken, row.names = FALSE)
check("  opal's report of catch not taken has the year and fleet", 5 %in% not_taken$step &&
        "a" %in% not_taken$fleet, nrow(not_taken))
cat(sprintf("  one cap for the event: fleet b loses %.0f%% of its catch in that year as well\n",
            100 * wb$catch_not_taken[10] / big$removals$catch[10]))
gb <- RTMB::MakeADFun(function(p) ns$.opal_engine_objective(p, big), big$parameters,
                      map = big$map, silent = TRUE)
check("  the gradient there is finite", all(is.finite(gb$gr(gb$par))), max(abs(gb$gr(gb$par))))

# 3.8 What it costs: operations on the tape.
ops <- function(x) {
  nrow(RTMB::MakeTape(function(v) ns$.opal_engine_objective(relist(v, x$parameters), x),
                      unlist(x$parameters))$data.frame())
}
few <- x
few$options$f_newton_steps <- 3L
size <- c(harvest_rate = ops(harvest), continuous_3_steps = ops(few), continuous_6_steps = ops(x))
cat("\nOperations on the tape:\n")
print(size)
cat(sprintf("each Newton step of each of the 12 removal events adds about %.0f operations\n",
            (size[[3]] - size[[2]]) / 36))
check("continuous F with 3 Newton steps costs less than 4 times the harvest rate",
      size[[2]] < 4 * size[[1]], size[[2]] / size[[1]])
time <- function(x) {
  obj <- RTMB::MakeADFun(function(p) ns$.opal_engine_objective(p, x), x$parameters, map = x$map,
                         silent = TRUE)
  1000 * system.time(for (i in 1:50) obj$gr(obj$par))[["elapsed"]] / 50
}
ms <- c(harvest_rate = time(harvest), continuous_3_steps = time(few), continuous_6_steps = time(x))
cat("Time of one gradient, ms:\n")
print(round(ms, 2))

# 3.9 An observation inside the interval is refused by the builder.
inside <- try(quiet(ns$.opal_engine_inputs(quiet(timing(base_config("continuous"), "index", "cpue",
                                                        fraction = 0.5)))), silent = TRUE)
check("an index at 0.5 of a step that a catch owns is refused by opal's builder",
      inherits(inside, "try-error"), 1)
cat(" ", conditionMessage(attr(inside, "condition")), "\n")

write.csv(do.call(rbind, results), "results.csv", row.names = FALSE)
cat("\nAll checks passed. Results are in results.csv.\n")
