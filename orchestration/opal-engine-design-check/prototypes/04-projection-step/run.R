# Prototype 04: a projection that advances one step from a supplied state and returns it.
# A SKETCH, NOT CODE FOR OPAL.
#
# Question: closed-loop simulation (management strategy evaluation) needs the model as a
# function "state + this step's catch and recruitment deviation -> next state + what would be
# observed". Can the new engine (opal 001a894f) give that as it is, inside the years of the
# model and beyond its last year, with the same numbers as a run in one go? What must the
# state hold, what does a step past the end need, and what does a call cost?
#
# Method: opal's own walk, called one step at a time. No function of opal is replaced.
# What is new is in three helpers: `step_events()`, `one_step()`, and `add_step()`, which
# adds a year to the tables of a model. See README.md.
#
# Run: Rscript --no-init-file run.R        (about 20 seconds)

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

base_config <- function(years = 2001:2012, fleets = c("a", "b"), n_age = 8) {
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
  quiet(opal_config(d, dt = 1, catch_method = "harvest_rate", biology = bio))
}

x <- quiet(ns$.opal_engine_inputs(base_config()))
set.seed(4)
p <- x$parameters
p$rdev_y <- rnorm(length(p$rdev_y), 0, 0.3)

# 2. The step function ------------------------------------------------------------------

# What does not change from step to step: made once.
prepare <- function(x, p) {
  curves <- ns$.opal_engine_curves(p, x)
  initial <- ns$.opal_initial_state(p, x, curves)
  list(curves = curves, stock_recruit = initial$stock_recruit, state = initial$state,
       removal = ns$.opal_removal_method(x$options$catch_method))
}
# The events of a step. Step 0 is the spawning record of the initial state.
step_events <- function(x, step) x$events[x$events$step == step, , drop = FALSE]

# One step: the state at its end, and what the step showed. `catch` replaces the catches of
# the step's removals (in the order of their rows); `deviation` is the recruitment deviation
# of the step for a step past the estimated ones.
one_step <- function(state, step, x, p, made, catch = NULL) {
  e <- step_events(x, step)
  rows <- which(x$removals$event %in% e$event)
  if (!is.null(catch)) x$removals$catch[rows] <- catch
  out <- ns$.opal_walk(state, e, x, made$curves, made$stock_recruit,
                       ns$.opal_recruitment_multiplier(p, x), made$removal, keep_history = TRUE)
  index <- which(x$index_records$event %in% e$event)
  list(state = out$state, index_quantity = out$vulnerable[index],
       catch = out$catch[rows], catch_at_age = out$catch_at_age[rows],
       spawning_output = out$spawning_output[e$ref[e$kind == "spawning"]],
       recruits = out$recruits[x$settlement$event %in% e$event], penalty = out$penalty)
}

# 3. Checks -------------------------------------------------------------------------------

# 3.1 Twelve calls of one step against one run of twelve steps.
whole <- ns$.opal_engine(p, x, keep_history = TRUE)
made <- prepare(x, p)
state <- ns$.opal_walk(made$state, step_events(x, 0L), x, made$curves, made$stock_recruit,
                       ns$.opal_recruitment_multiplier(p, x))$state
steps <- vector("list", 12)
for (s in 1:12) {
  steps[[s]] <- one_step(state, s, x, p, made)
  state <- steps[[s]]$state
}
d <- max(abs(state$numbers - whole$numbers_end), abs(state$numbers_unfished - whole$numbers_unfished_end))
check("12 calls of one step: numbers at the end, fished and unfished, against one run", d == 0, d)
d <- max(abs(sapply(steps, `[[`, "spawning_output") - whole$spawning_output[-1]),
         abs(sapply(steps, `[[`, "index_quantity") - whole$vulnerable),
         abs(unlist(lapply(steps, `[[`, "catch")) - whole$catch),
         abs(sapply(steps, `[[`, "recruits") - whole$recruits))
check("  spawning output, index quantity, catch and recruits of every step", d == 0, d)

# 3.2 What the state must hold. A state handed over from outside: numbers at age only (the
# spawning records of earlier steps are not needed while recruits settle in the step in
# which they were spawned; with a delay the state must carry that many records).
outside <- list(numbers = steps[[6]]$state$numbers,
                numbers_unfished = steps[[6]]$state$numbers_unfished,
                spawning_output = list(), spawning_output_unfished = list())
state <- outside
for (s in 7:12) state <- one_step(state, s, x, p, made)$state
d <- max(abs(state$numbers - whole$numbers_end))
check("from a state of numbers at age alone, handed over after year 6: numbers at the end", d == 0, d)
cat(sprintf("  the state: numbers [%d ages, %d partition], fished and unfished; delay of settlement %s\n",
            nrow(outside$numbers), ncol(outside$numbers),
            paste(unique(x$settlement$spawning_record - x$settlement$step - 1L), collapse = ",")))

# 3.3 A closed loop: each year's catch is set from the index quantity of the year before
# (a harvest rule: 5% of it to each fleet). The same catches in one run give the same stock.
state <- steps[[3]]$state
seen <- steps[[3]]$index_quantity
set <- numeric()
for (s in 4:12) {
  catch <- rep(0.05 * seen, 2)
  out <- one_step(state, s, x, p, made, catch = catch)
  state <- out$state
  seen <- out$index_quantity
  set <- c(set, catch)
}
x_loop <- x
later <- x$events$step[match(x$removals$event, x$events$event)] >= 4
x_loop$removals$catch[later] <- set
again <- ns$.opal_engine(p, x_loop, keep_history = TRUE)
d <- max(abs(state$numbers - again$numbers_end))
check("closed loop over years 4 to 12: numbers at the end against one run with those catches",
      d == 0, d)
cat(sprintf("  catches set by the rule, t per fleet: %s\n", paste(round(set[c(TRUE, FALSE)]), collapse = " ")))

# 3.4 Past the last year. `add_step()` adds a year to the tables: the last year's events,
# removals and settlement again, with a recruitment deviation given as a number (the
# constant part of the deviation map: no parameter is added) and no observations.
add_step <- function(x, catch, deviation = 0) {
  n <- max(x$events$step)
  e <- x$events[x$events$step == n & x$events$kind %in%
                  c("removal", "survival", "ageing", "spawning", "settlement"), ]
  old <- e$event
  e$event <- max(x$events$event) + seq_len(nrow(e))
  e$step <- n + 1L
  # The removals of the new year, without samples.
  r <- x$removals[x$removals$event %in% old, ]
  r$event <- e$event[match(r$event, old)]
  r$catch <- catch
  r$accumulator <- NA_integer_
  # Spawning has one more record; settlement one more row, with its own deviation.
  e$ref[e$kind == "spawning"] <- max(x$events$ref[x$events$kind == "spawning"]) + 1L
  s <- x$settlement[x$settlement$event %in% old, ]
  s$event <- e$event[match(s$event, old)]
  s$step <- n + 1L
  s$spawning_record <- s$spawning_record + 1L
  s$settlement <- max(x$settlement$settlement) + seq_len(nrow(s))
  s$deviation <- length(x$deviation_map$r0) + 1L
  e$ref[e$kind == "settlement"] <- max(x$events$ref[x$events$kind == "settlement"]) + 1L
  x$deviation_map$r0 <- c(x$deviation_map$r0, deviation)
  # The terminal event stays the last one.
  last <- x$events$kind == "terminal"
  x$events <- rbind(x$events[!last, ], e, transform(x$events[last, ], step = n + 1L,
                                                    event = max(e$event) + 1L))
  x$removals <- rbind(x$removals, r)
  x$settlement <- rbind(x$settlement, s)
  x
}
x13 <- add_step(x, catch = c(100, 100))
cat("  tables that add_step() writes to: events, removals, settlement, deviation_map$r0\n")
made13 <- prepare(x13, p)
state <- one_step(steps[[12]]$state, 13L, x13, p, made13)$state
# The same model set up with 13 years of data, the deviation of year 13 at 0.
y <- quiet(ns$.opal_engine_inputs(base_config(years = 2001:2013)))
stopifnot(identical(names(y$parameters), names(p)))
p13 <- p
p13$rdev_y <- c(p$rdev_y, 0)
longer <- ns$.opal_engine(p13, y, keep_history = TRUE)
d <- max(abs(state$numbers / longer$numbers_end - 1))
check("one year past the end against the model set up with 13 years: numbers at the end", d < 1e-12, d)
# Ten more years with process error, and the same again from the same seed.
project <- function(seed) {
  set.seed(seed)
  xp <- x
  state <- steps[[12]]$state
  sb <- numeric()
  for (s in 13:22) {
    xp <- add_step(xp, catch = c(80, 80), deviation = rnorm(1, 0, 0.6))
    out <- one_step(state, s, xp, p, prepare(xp, p))
    state <- out$state
    sb <- c(sb, out$spawning_output)
  }
  sb
}
a <- project(1)
check("ten years past the end with random recruitment: the same from the same seed",
      identical(a, project(1)) && !identical(a, project(2)), 0)
cat(sprintf("  spawning output of years 13 to 22: %s\n", paste(round(a), collapse = " ")))
# A deviation of the new year is exp(deviation - bias adjustment x sigma_r^2 / 2) on the curve.
x14 <- add_step(x13, catch = c(100, 100), deviation = 0.5)
out0 <- one_step(state, 14L, add_step(x13, catch = c(100, 100)), p, made13)
out5 <- one_step(state, 14L, x14, p, made13)
d <- abs(out5$recruits / out0$recruits / exp(0.5) - 1)
check("  a deviation of 0.5 in a projected year multiplies its recruits by exp(0.5)", d < 1e-12, d)

# 3.5 What a call costs. The walk prepares its tables at every call, so a call costs with
# the size of the whole model, not of the step.
time_of <- function(n_years) {
  x <- quiet(ns$.opal_engine_inputs(base_config(years = 2001:(2000 + n_years))))
  p <- x$parameters
  made <- prepare(x, p)
  state <- ns$.opal_walk(made$state, step_events(x, 0L), x, made$curves, made$stock_recruit,
                         ns$.opal_recruitment_multiplier(p, x))$state
  one <- system.time(for (i in 1:5) ns$.opal_engine(p, x))[["elapsed"]] / 5
  each <- system.time(for (i in 1:20) one_step(state, 1L, x, p, made))[["elapsed"]] / 20
  c(years = n_years, whole_run_ms = 1000 * one, one_step_ms = 1000 * each,
    whole_run_per_year_ms = 1000 * one / n_years)
}
cost <- rbind(time_of(12), time_of(48), time_of(96))
cat("\nTime of a run in one go and of one call of one step, by the length of the model:\n")
print(round(cost, 2))
check("one step of a long model costs more than one step of a short one (the call prepares all years)",
      cost[3, "one_step_ms"] > 1.5 * cost[1, "one_step_ms"], cost[3, "one_step_ms"] / cost[1, "one_step_ms"])

write.csv(do.call(rbind, results), "results.csv", row.names = FALSE)
write.csv(round(cost, 3), "cost.csv", row.names = FALSE)
cat("\nAll checks passed. Results are in results.csv and cost.csv.\n")
