# Prototype 02: two areas with movement on opal's new engine. A SKETCH, NOT CODE FOR OPAL.
#
# Question: what has to change in the new engine (opal 001a894f) for two areas with movement
# at the end of each step, a recruitment split between the areas, and fleets that fish in one
# area each? What does the harvest-rate cap, one factor per removal event, then do, and is the
# initial state still an equilibrium?
#
# Method: opal's verbs write the partitions, opal's builder makes the inputs, opal's walk runs
# every event. Movement is applied between two calls of the walk (which starts from a state
# and returns one, ENGINE-SPEC R22). Three functions of opal are replaced in memory.
# See README.md.
#
# Run: Rscript --no-init-file run.R        (about 10 seconds)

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
original <- list()
patch <- function(name, f) {
  original[[name]] <<- get(name, ns)
  environment(f) <- ns
  unlockBinding(name, ns)
  assign(name, f, ns)
  lockBinding(name, ns)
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

# The inputs of the model with the areas north and south. opal's verb writes the partitions
# and opal's builder makes the tables; the rest is what setup would add for stage 11b:
# * `fleet_area`: the partitions that each fleet fishes in (NULL: every fleet in both);
# * `settlement`: one row per step and area, with the share of the recruits that settle there;
# * `move_logit`, two parameters: the share that moves north to south, and back, per step;
# * `options$movement`: whether the initial state is the equilibrium with movement.
area_inputs <- function(cfg, fleet_area = NULL, share = c(0.5, 0.5), move = c(0.1, 0.1),
                        initial_with_movement = TRUE) {
  cfg <- quiet(partition(cfg, areas = c("north", "south")))
  x <- quiet(ns$.opal_engine_inputs(cfg))
  s <- x$settlement
  x$settlement <- do.call(rbind, lapply(1:2, function(p) {
    s$partition_set <- match(c("north", "south")[p], names(x$partition_sets))
    s$share <- share[p]
    s
  }))
  x$settlement <- x$settlement[order(x$settlement$event), ]
  x$settlement$settlement <- seq_len(nrow(x$settlement))
  x$parameters$move_logit <- qlogis(move)
  x$options$initial_with_movement <- initial_with_movement
  # Which partitions each selectivity version acts in. A version belongs to one fleet here.
  # In opal the area would belong to the removal row and the record, not to the version, so
  # that fleets of two areas can share (mirror) a curve.
  acts <- matrix(1, nrow(x$versions), 2L)
  for (fleet in names(fleet_area)) {
    rows <- which(x$versions$name == fleet & grepl("^selectivity", x$versions$quantity))
    acts[rows, ] <- rep(as.numeric(c("north", "south") == fleet_area[[fleet]]), each = length(rows))
  }
  x$selectivity_acts <- acts
  x
}

# 2. The patches --------------------------------------------------------------------------

# The share of the fish of area i (row) that are in area j (column) after a movement event.
movement_matrix <- function(parameters) {
  "c" <- ADoverload("c")
  p <- 1 / (1 + exp(-parameters$move_logit))
  x <- c(1 - p[1], p[2], p[1], 1 - p[2])
  dim(x) <- c(2L, 2L)
  x
}
# The operator: numbers [age, area] after movement. One matrix product for all ages.
walk_movement <- function(N, movement) .opal_engine_product(N, movement)

# Numbers at age and area per recruit with movement at the end of each step, after survival
# and before ageing: L[a + 1, ] = (L[a, ] S[a]) T, and the plus group is the sum of that
# series, L[n, ] = x (I - S[n] T)^-1. opal's .opal_survivorship() is the case T = I.
survivorship_with_movement <- function(survival, entry, movement) {
  "[<-" <- ADoverload("[<-")
  "c" <- ADoverload("c")
  n <- length(survival)
  L <- matrix(0, n, length(entry)) + 0 * movement[1, 1]
  L[1, ] <- entry
  for (a in seq_len(n - 1L)) {
    row <- L[a, ] * survival[a]
    dim(row) <- c(1L, length(entry))
    L[a + 1L, ] <- .opal_engine_product(row, movement)[1, ]
  }
  last <- L[n, ]
  dim(last) <- c(1L, length(entry))
  L[n, ] <- .opal_engine_product(last, RTMB::solve(diag(length(entry)) - survival[n] * movement))[1, ]
  L
}

# Patch 1 of 3. .opal_engine(): the walk with a movement event at the end of every step,
# before ageing (the order of ENGINE-SPEC R10). opal's .opal_walk() runs every event, in two
# calls per step, and movement acts on the state between them. In opal this is one more
# branch in the switch of .opal_walk() and the operator above.
engine_with_movement <- function(parameters, inputs, keep_history = FALSE,
                                 removal = .opal_removal_method(inputs$options$catch_method)) {
  "[<-" <- ADoverload("[<-")
  curves <- .opal_engine_curves(parameters, inputs)
  initial <- .opal_initial_state(parameters, inputs, curves)
  movement <- movement_matrix(parameters)
  state <- initial$state
  if (inputs$options$initial_with_movement) {
    # The unfished equilibrium of the walk. No initial F in this sketch.
    M <- curves$biology[[1L]]$natural_mortality
    L <- survivorship_with_movement(exp(-M), .opal_first_entry(inputs), movement)
    state$numbers <- state$numbers_unfished <- initial$stock_recruit$R0 * L
  }
  multiplier <- .opal_recruitment_multiplier(parameters, inputs)
  e <- inputs$events
  vulnerable <- numeric(nrow(inputs$index_records))
  compositions <- vector("list", nrow(inputs$accumulators))
  penalty <- 0
  kept <- list(numbers = list(), numbers_unfished = list(),
               catch = rep(NA_real_, nrow(inputs$removals)), cap = numeric())
  for (step in sort(unique(e$step))) {
    of_step <- e[e$step == step, , drop = FALSE]
    from_ageing <- seq_len(nrow(of_step)) >= match("ageing", of_step$kind, nomatch = 1L)
    if (keep_history && step > 0L) {
      kept$numbers <- c(kept$numbers, list(state$numbers))
      kept$numbers_unfished <- c(kept$numbers_unfished, list(state$numbers_unfished))
    }
    for (part in list(of_step[!from_ageing, , drop = FALSE], of_step[from_ageing, , drop = FALSE])) {
      if (!nrow(part)) next
      out <- .opal_walk(state, part, inputs, curves, initial$stock_recruit, multiplier, removal,
                        keep_history)
      state <- out$state
      penalty <- penalty + out$penalty
      i <- which(inputs$index_records$event %in% part$event)
      if (length(i)) vulnerable[i] <- out$vulnerable[i]
      a <- unique(stats::na.omit(c(part$ref[part$kind == "snapshot"],
        inputs$removals$accumulator[inputs$removals$event %in% part$event])))
      compositions[a] <- out$compositions[a]
      if (keep_history) {
        k <- which(!is.na(out$catch))
        kept$catch[k] <- out$catch[k]
        kept$cap <- c(kept$cap, out$cap[!is.na(out$cap)])
      }
      if (step > 0L && !all(from_ageing) && identical(part$kind[1L], of_step$kind[1L]) &&
          !from_ageing[1L]) {
        # The end of the step, before ageing: movement, of the fished and the unfished stock.
        state$numbers <- walk_movement(state$numbers, movement)
        state$numbers_unfished <- walk_movement(state$numbers_unfished, movement)
      }
    }
  }
  empty <- vapply(compositions, is.null, NA)
  compositions[empty] <- list(matrix(0, inputs$options$n_age, nrow(inputs$partitions)))
  c(list(spawning_output = out$spawning_output,
         spawning_output_unfished = out$spawning_output_unfished, vulnerable = vulnerable,
         compositions = compositions, penalty = penalty + initial$penalty,
         initial_penalty = initial$penalty, numbers_end = state$numbers,
         numbers_unfished_end = state$numbers_unfished),
    if (keep_history) list(
      numbers = simplify2array(kept$numbers), numbers_unfished = simplify2array(kept$numbers_unfished),
      catch = kept$catch, catch_not_taken = inputs$removals$catch - kept$catch, cap = kept$cap),
    curves, initial$stock_recruit[c("B0", "R0", "alpha", "beta")],
    list(sigma_r = exp(parameters$log_sigma_r)))
}

# Patch 2 of 3. .opal_engine_curves(): selectivity as [age, area], 0 in an area where the
# fleet does not fish; the key and the curve at length (R58) as lists by area. The biology is
# one for both areas, so its curves stay vectors.
area_curves <- function(parameters, inputs) {
  "c" <- ADoverload("c")
  P <- nrow(inputs$partitions)
  acts <- inputs$selectivity_acts
  side_by_side <- function(curve, s) {
    x <- do.call(c, lapply(seq_len(P), function(p) curve * acts[s, p]))
    dim(x) <- c(length(curve), P)
    x
  }
  by_area <- function(curves) lapply(curves, function(of_biology) {
    lapply(seq_along(of_biology), function(s) {
      if (!is.null(of_biology[[s]])) side_by_side(of_biology[[s]], s)
    })
  })
  one <- original_curves(parameters, inputs)
  for (b in seq_along(one$biology)) one$biology[[b]]$key <- rep(list(one$biology[[b]]$key), P)
  one$selectivity <- by_area(one$selectivity)
  one$selected_weight <- by_area(one$selected_weight)
  one$selectivity_at_length <- lapply(seq_along(one$selectivity_at_length), function(s) {
    curve <- one$selectivity_at_length[[s]]
    if (!is.null(curve)) lapply(seq_len(P), function(p) curve * acts[s, p])
  })
  one
}

# Patch 3 of 3. .opal_composition_binned(): the curve at length inside the sum over
# partitions, as in prototype 01. A fleet with a kept curve (R58) collects numbers *before*
# selectivity, so without this its samples would count the fish of the other area.
by_partition_binned <- function(wanted, compositions, keys, schemes,
                                curves = vector("list", length(compositions))) {
  lapply(seq_len(nrow(wanted)), function(i) {
    A <- compositions[[wanted$accumulator[i]]]
    key <- keys[[wanted$biology[i]]]
    curve <- if (length(curves)) curves[[wanted$accumulator[i]]]
    at_length <- Reduce(`+`, lapply(seq_along(key), function(g) {
      y <- .opal_engine_product(key[[g]], A[, g, drop = FALSE])[, 1L]
      if (is.null(curve)) y else y * curve[[g]]
    }))
    dim(at_length) <- c(length(at_length), 1L)
    .opal_engine_product(schemes[[wanted$scheme[i]]]$rebin, at_length)[, 1L]
  })
}

# The model with one area, before anything is replaced.
cfg <- base_config()
one <- quiet(ns$.opal_engine_inputs(cfg))
one_value <- ns$.opal_engine(one$parameters, one, keep_history = TRUE)
one_terms <- unlist(ns$.opal_engine_terms(one$parameters, one))

original_curves <- ns$.opal_engine_curves
# The new operators call opal's internal functions, as the patches do.
environment(walk_movement) <- environment(survivorship_with_movement) <- ns
patch(".opal_engine_curves", area_curves)
patch(".opal_composition_binned", by_partition_binned)
patch(".opal_engine", engine_with_movement)

value <- function(x, p = x$parameters) ns$.opal_engine(p, x, keep_history = TRUE)
terms <- function(x, p = x$parameters) unlist(ns$.opal_engine_terms(p, x))

# 3. Checks -------------------------------------------------------------------------------

# 3.1 Every fleet in both areas: the distribution of the fish does not matter, so any
# split of the recruits and any movement give the model with one area.
x <- area_inputs(cfg, share = c(0.7, 0.3), move = c(0.25, 0.05))
d <- max(abs(terms(x) / one_terms - 1), na.rm = TRUE)
check("fleets in both areas, split 0.7/0.3, movement 0.25 and 0.05: terms of the objective", d < 1e-10, d)
w <- value(x)
d <- max(abs(apply(w$numbers, c(1, 3), sum) / one_value$numbers[, 1, 1:12] - 1))
check("  numbers at age, summed over the areas, against one area", d < 1e-10, d)

# 3.2 Fleet a in the north, fleet b in the south, full mixing at the end of each step and
# half of the recruits in each area: each fleet meets half of the fish, takes its catch from
# them, and mixing spreads the loss. Again the model with one area (the index sees half of
# the fish, which the centred index does not notice).
areas <- list(a = "north", b = "south")
x <- area_inputs(cfg, areas, move = c(0.5, 0.5))
p <- x$parameters
d <- max(abs(terms(x, p) / one_terms - 1), na.rm = TRUE)
# (1e-10, not 1e-16: the engine adds 1e-6 to the index quantity, which is now half as large.)
check("fleets in one area each, full mixing: terms of the objective against one area", d < 1e-8, d)
w <- value(x, p)
d <- max(abs(w$spawning_output / one_value$spawning_output - 1))
check("  spawning output", d < 1e-8, d)
cat(sprintf("  (cap factor of step 1, 1 = no cut: %.12f with areas, %.12f with one)\n", w$cap[1],
            one_value$cap[1]))

# 3.3 Partial movement. Fish are neither made nor lost by it: the unfished numbers at age,
# summed over the areas, are those of one area, whatever the movement.
x <- area_inputs(cfg, areas, share = c(0.7, 0.3), move = c(0.25, 0.05))
w <- value(x)
d <- max(abs(apply(w$numbers_unfished, c(1, 3), sum) / one_value$numbers_unfished[, 1, 1:12] - 1))
check("partial movement: unfished numbers at age over both areas against one area", d < 1e-12, d)

# The initial state. With the equilibrium of the walk (survival, movement, ageing; recruits
# split 0.7/0.3) the unfished stock stays where it is in every area.
# (Measured as the share of each age but the plus group that is in the north: the recruits of
# the walk carry the bias adjustment and those of the initial state do not, with one area
# too, so the numbers change, and so does the mix of ages in the plus group.)
north <- function(N) (N[, 1] / rowSums(N))[-nrow(N)]
drift <- function(w) max(abs(north(w$numbers_unfished[, , 12]) / north(w$numbers_unfished[, , 1]) - 1))
check("  initial state with movement: the share of each age in the north does not change in 11 years",
      drift(w) < 1e-12, drift(w))
# By hand for the plus group of 3 ages: series summed to 400 terms.
S <- exp(-0.2)
mv <- matrix(c(0.75, 0.05, 0.25, 0.95), 2)
series <- Reduce(`+`, lapply(0:400, function(k) {
  Reduce(`%*%`, rep(list(S * mv), k), diag(2))
}))
L8 <- (c(0.7, 0.3) %*% Reduce(`%*%`, rep(list(S * mv), 7), diag(2))) %*% series
d <- max(abs(w$numbers_unfished[8, , 1] / (w$R0 * L8) - 1))
check("  plus group by area against the series summed by hand", d < 1e-10, d)
# With opal's initial state, which knows no movement, it is no equilibrium:
old <- value(area_inputs(cfg, areas, share = c(0.7, 0.3), move = c(0.25, 0.05),
                         initial_with_movement = FALSE))
cat(sprintf("  opal's initial state (no movement in it): the share in the north changes by up to %.0f%%\n",
            100 * drift(old)))
check("  opal's initial state is not the equilibrium of a model with movement", drift(old) > 0.1,
      drift(old))

# 3.4 The gradient, movement included.
x$map$move_logit <- NULL
obj <- RTMB::MakeADFun(function(p) ns$.opal_engine_objective(p, x), x$parameters, map = x$map,
                       silent = TRUE)
g <- obj$gr(obj$par)
h <- 1e-5
fd <- vapply(seq_along(obj$par), function(i) {
  up <- down <- obj$par
  up[i] <- up[i] + h
  down[i] <- down[i] - h
  (obj$fn(up) - obj$fn(down)) / (2 * h)
}, 1)
d <- max(abs(g - fd) / (1 + abs(fd)))
check(sprintf("  gradient on the tape against central differences (%d parameters)", length(g)),
      d < 1e-6, d)
k <- which(names(obj$par) == "move_logit")
check("  the two movement rates have a gradient", all(abs(g[k]) > 1e-8), min(abs(g[k])))

# 3.5 The cap. In year 5 fleet a is given a catch that the north does not hold.
# One removal event for both fleets: one factor cuts the catch of fleet b in the south too.
too_much <- function(x) {
  k <- x$removals$fleet == "a" & x$removals$event == unique(x$removals$event)[5]
  x$removals$catch[k] <- 1e4
  x
}
together <- too_much(x)
w <- value(together)
r <- together$removals
k <- which(r$fleet == "b" & r$event == unique(r$event)[5])
lost <- w$catch_not_taken[k] / r$catch[k]
cat(sprintf("  one event for both areas: cap factor %.4f; fleet b in the south loses %.1f%% of its catch\n",
            w$cap[5], 100 * lost))
check("one removal event: the catch of the south is cut although its fish are there", lost > 0.5, lost)

# One removal event per area at the same time: setup's work, no change to the engine. The
# events of the south get numbers of their own and follow those of the north.
by_area <- function(x, fleet = "b") {
  e <- x$events
  r <- x$removals
  for (event in unique(r$event)) {
    row <- match(event, e$event)
    new <- e[row, ]
    new$event <- max(e$event) + 1L
    new$ref <- NA_integer_
    e <- rbind(e[seq_len(row), ], new, e[-seq_len(row), ])
    r$event[r$event == event & r$fleet == fleet] <- new$event
  }
  x$events <- e
  x$removals <- r
  x
}
apart <- too_much(by_area(x))
w2 <- value(apart)
k2 <- which(apart$removals$fleet == "b" &
              apart$events$step[match(apart$removals$event, apart$events$event)] == 5)
lost2 <- w2$catch_not_taken[k2] / apart$removals$catch[k2]
check("one removal event per area: the south takes its whole catch", abs(lost2) < 1e-6, lost2)
d <- max(abs(terms(by_area(x)) / terms(x) - 1), na.rm = TRUE)
check("  and where the cap does not act, the two layouts give the same objective", d < 1e-12, d)

# 3.6 What two areas cost: operations on the tape, every parameter free.
ops <- function(f, parameters) {
  nrow(RTMB::MakeTape(function(v) f(relist(v, parameters)), unlist(parameters))$data.frame())
}
size <- c(two_areas = ops(function(p) ns$.opal_engine_objective(p, x), x$parameters))
unlockBinding(".opal_engine", ns); assign(".opal_engine", original[[".opal_engine"]], ns)
unlockBinding(".opal_engine_curves", ns); assign(".opal_engine_curves", original_curves, ns)
unlockBinding(".opal_composition_binned", ns)
assign(".opal_composition_binned", original[[".opal_composition_binned"]], ns)
size <- c(one_area = ops(function(p) ns$.opal_engine_objective(p, one), one$parameters), size)
cat("\nOperations on the tape:\n")
print(size)
moved <- 2 * 12 * (8 * 2 * 2 + 8 * 2)
cat(sprintf("of which the 24 movement events (fished and unfished) are at most %d scalar operations as sums, or 24 atomic products\n", moved))
check("the tape of two areas is at most 2.5 times that of one", size[[2]] < 2.5 * size[[1]],
      size[[2]] / size[[1]])

write.csv(do.call(rbind, results), "results.csv", row.names = FALSE)
cat("\nAll checks passed. Results are in results.csv.\n")
