# Prototype 01: two sexes on opal's new engine. A SKETCH, NOT CODE FOR OPAL.
#
# Question: how much of the new engine (opal 001a894f) has to change so that a model with
# two sexes runs: growth and natural mortality by sex, spawning output from females,
# selectivity of one sex as an offset from the other, and joint sex-by-length compositions?
#
# Method: the configuration is written with opal's own verbs, the inputs are made by opal's
# own builder, and the engine is opal's own. Three functions of opal are replaced in memory
# (`patch()` below); the list of patches, and of the edits to the inputs that setup would
# make, is the result. See README.md.
#
# Run: Rscript --no-init-file run.R        (about a minute)

lib <- "/opt/lib301merge"                  # the library that holds opal at 001a894f
suppressPackageStartupMessages({
  library(RTMB)
  library(opal, lib.loc = lib)
})
ns <- asNamespace("opal")
quiet <- function(x) suppressMessages(suppressWarnings(x))
`%||%` <- function(a, b) if (is.null(a)) b else a
results <- list()
check <- function(name, ok, value = NA_real_) {
  results[[length(results) + 1L]] <<- data.frame(check = name, value = value, passed = isTRUE(ok))
  cat(sprintf("%-78s %-12s %s\n", name, format(signif(value, 4)), if (isTRUE(ok)) "ok" else "FAILED"))
  if (!isTRUE(ok)) stop("check failed: ", name, call. = FALSE)
}

# Replaces a function of opal in memory, for this session only.
original <- list()
patch <- function(name, f) {
  original[[name]] <<- get(name, ns)
  environment(f) <- ns
  unlockBinding(name, ns)
  assign(name, f, ns)
  lockBinding(name, ns)
}

# 1. A small model, written with opal's verbs -------------------------------------------

# Two fleets with catch in weight and length compositions, one index, 12 years, 8 ages.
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

# The same with two sexes. opal's verbs write all of it but the last two edits.
two_sex_config <- function(cfg, male_M = 0.2, male_L2 = 80) {
  cfg <- quiet(partition(cfg, sex = c("female", "male")))
  sexes <- by_partitions(c("female", "male"))
  cfg <- quiet(vary(cfg, "growth", by = sexes))
  cfg <- quiet(vary(cfg, "natural_mortality", by = sexes))
  cfg <- quiet(vary(cfg, "selectivity_length", "a", by = sexes))
  p <- cfg$parameters
  p$init[p$quantity == "natural_mortality" & p$version == "base_male"] <- male_M
  p$init[p$parameter == "growth_L2" & p$version == "base_male"] <- male_L2
  # Spawning output comes from the females: the sex ratio at age is no longer a curve but a
  # consequence of the numbers, so it is set to 1, and the spawning row names the females.
  p$init[p$quantity == "sex_ratio"] <- 1
  cfg$parameters <- p
  cfg$spawning$group <- "female"
  cfg
}

# 2. What setup would add to the inputs -------------------------------------------------

# The row of `biology` of partition `p` at each `step`: opal's .opal_engine_biology_at()
# gives that of partition 1 only.
biology_row <- function(inputs, step, p) {
  q <- ns$.opal_engine_biology_quantities
  id <- do.call(paste, lapply(q, function(q) {
    ns$.opal_engine_version_at(inputs$version_index, q, NA_character_, step, p)
  }))
  b <- inputs$biology
  has <- vapply(inputs$partition_sets[b$partition_set], function(set) p %in% set, NA)
  b$biology[has][match(id, do.call(paste, b[q])[has])]
}

# The selectivity version of a fleet for partition `p`: opal's .opal_engine_selectivity_at()
# with the partition as an argument.
selectivity_version <- function(inputs, fleet, step, p) {
  at <- function(q) ns$.opal_engine_version_at(inputs$version_index, q, fleet, step, p)
  at_length <- at("selectivity_length")
  none <- is.na(at_length) | inputs$versions$form[at_length] %in% "none"
  at_length[none] <- at("selectivity_age")[none]
  at_length
}

# `inputs` with two new tables, `biology_sets` and `selectivity_sets`: a row of each names
# one row of `biology`, or one selectivity version, per partition. Events and records then
# name a set where they named a row or a version. Also `spawning_share`, the part of each
# partition's spawning potential that counts (the table `spawning`, W of DESIGN 5.4), which
# opal's inputs do not carry.
add_sets <- function(inputs, cfg) {
  P <- nrow(inputs$partitions)
  tuple <- function(f, ...) {
    m <- vapply(seq_len(P), function(p) as.integer(f(..., p)), integer(length(..1)))
    matrix(m, ncol = P)
  }
  as_set <- function(m, known) {
    key <- apply(m, 1L, paste, collapse = " ")
    new <- setdiff(unique(key[!grepl("NA", key)]), rownames(known))
    known <- rbind(known, matrix(as.integer(unlist(strsplit(new, " "))), ncol = P, byrow = TRUE,
                                 dimnames = list(new, NULL)))
    list(id = match(key, rownames(known)), known = known)
  }
  e <- inputs$events
  step_of <- function(event) pmax(e$step[match(event, e$event)], 1L)

  uses <- !is.na(e$biology)
  x <- as_set(tuple(function(step, p) biology_row(inputs, step, p), pmax(e$step[uses], 1L)),
              matrix(integer(), 0L, P))
  inputs$events$biology[uses] <- x$id
  inputs$biology_sets <- x$known
  a <- inputs$accumulators
  first <- ifelse(is.na(a$open), 1L, step_of(a$open))
  r <- inputs$composition_records
  inputs$composition_records$biology <-
    as_set(tuple(function(step, p) biology_row(inputs, step, p), first[r$accumulator]),
           inputs$biology_sets)$id

  known <- matrix(integer(), 0L, P)
  set <- function(fleet, step) {
    x <- as_set(tuple(function(fleet, step, p) selectivity_version(inputs, fleet, step, p),
                      fleet, step), known)
    known <<- x$known
    x$id
  }
  inputs$removals$selectivity <- set(inputs$removals$fleet, step_of(inputs$removals$event))
  i <- inputs$index_records
  inputs$index_records$selectivity <- set(cfg$data$indices$fleet[i$row], step_of(i$event))
  snapshot <- !is.na(a$selectivity)
  inputs$accumulators$selectivity[snapshot] <- set(a$fleet[snapshot], first[snapshot])
  if (nrow(inputs$initial_removals)) {
    inputs$initial_removals$selectivity <- set(inputs$initial_removals$fleet,
                                               rep(1L, nrow(inputs$initial_removals)))
  }
  inputs$selectivity_sets <- known

  share <- numeric(P)
  for (k in seq_len(nrow(cfg$spawning))) {
    set_k <- inputs$partition_sets[[cfg$spawning$group[k]]]
    share[set_k] <- share[set_k] + cfg$spawning$share[k]
  }
  inputs$spawning_share <- share
  inputs
}

# 3. The patches: what the engine itself has to learn -------------------------------------

# Patch 1 of 3. .opal_engine_curves(): every curve as [age, partition].
# opal's function makes the curves of each row of `biology` and of each pair of a row and a
# selectivity version that an event uses. It is called here unchanged, for every pair that
# any partition uses, and its vectors are then put side by side by set. In opal this is the
# last third of the function and .opal_engine_selectivity_pairs(), not a new function.
by_partition_curves <- function(parameters, inputs) {
  "c" <- ADoverload("c")
  side_by_side <- function(columns) {
    if (any(vapply(columns, is.null, NA))) return(NULL)
    x <- do.call(c, columns)
    dim(x) <- c(length(columns[[1L]]), length(columns))
    x
  }
  B <- inputs$biology_sets
  S <- inputs$selectivity_sets
  P <- ncol(B)
  e <- inputs$events
  # Which sets of biology and selectivity meet, and whether in weight.
  met <- unique(rbind(
    data.frame(b = e$biology[match(inputs$removals$event, e$event)],
               s = inputs$removals$selectivity, w = inputs$removals$in_weight),
    data.frame(b = e$biology[e$kind == "index"],
               s = inputs$index_records$selectivity[e$ref[e$kind == "index"]],
               w = inputs$index_records$in_weight[e$ref[e$kind == "index"]]),
    data.frame(b = e$biology[e$kind == "snapshot"],
               s = inputs$accumulators$selectivity[e$ref[e$kind == "snapshot"]],
               w = rep(FALSE, sum(e$kind == "snapshot"))),
    data.frame(b = rep(e$biology[e$kind == "spawning"][1L], nrow(inputs$initial_removals)),
               s = inputs$initial_removals$selectivity,
               w = rep(FALSE, nrow(inputs$initial_removals)))))
  pairs <- unique(do.call(rbind, lapply(seq_len(nrow(met)), function(i) {
    data.frame(biology = B[met$b[i], ], version = S[met$s[i], ], in_weight = met$w[i])
  })))
  # opal's own curves, asked for through tables that name every pair once.
  plain <- inputs
  plain$events <- data.frame(
    event = seq_len(nrow(pairs) + 1L), kind = c("spawning", rep("index", nrow(pairs))),
    biology = c(1L, pairs$biology), ref = c(1L, seq_len(nrow(pairs))))
  plain$index_records <- data.frame(selectivity = pairs$version, in_weight = pairs$in_weight)
  plain$removals <- inputs$removals[0L, ]
  plain$accumulators <- inputs$accumulators[0L, ]
  plain$initial_removals <- inputs$initial_removals[0L, ]
  one <- original_curves(parameters, plain)

  biology <- lapply(seq_len(nrow(B)), function(k) {
    rows <- one$biology[B[k, ]]
    column <- function(name) side_by_side(lapply(rows, `[[`, name))
    spawning <- Map(function(row, share) row$spawning_potential * share, rows,
                    inputs$spawning_share)
    list(length = column("length"), sd = column("sd"), key = lapply(rows, `[[`, "key"),
         weight = column("weight"), natural_mortality = column("natural_mortality"),
         spawning_potential = side_by_side(spawning))
  })
  by_set <- function(curves) {
    lapply(seq_len(nrow(B)), function(k) lapply(seq_len(nrow(S)), function(s) {
      side_by_side(lapply(seq_len(P), function(p) curves[[B[k, p]]][[S[s, p]]]))
    }))
  }
  # The curve at length of each partition, for a fleet that keeps it within an age (R58).
  at_length <- lapply(seq_len(nrow(S)), function(s) {
    curves <- one$selectivity_at_length[S[s, ]]
    if (!any(vapply(curves, is.null, NA))) curves
  })
  list(biology = biology, selectivity = by_set(one$selectivity),
       selected_weight = by_set(one$selected_weight), selectivity_at_length = at_length)
}

# Patch 2 of 3. .opal_composition_binned(): the curve at length inside the sum over
# partitions, as ENGINE-SPEC section 6 defines it ("the curve s belongs to the partition"),
# and bins by sex for a scheme that asks for them (`blocks`: a list of sets of partitions,
# each with its own bins; none: all partitions together). This is the plain form, one
# product per sample: opal's batched one would be changed in the same two places.
by_partition_binned <- function(wanted, compositions, keys, schemes,
                                curves = vector("list", length(compositions))) {
  "c" <- ADoverload("c")
  lapply(seq_len(nrow(wanted)), function(i) {
    A <- compositions[[wanted$accumulator[i]]]
    key <- keys[[wanted$biology[i]]]
    curve <- if (length(curves)) curves[[wanted$accumulator[i]]]
    scheme <- schemes[[wanted$scheme[i]]]
    at_length <- lapply(seq_along(key), function(g) {
      y <- .opal_engine_product(key[[g]], A[, g, drop = FALSE])[, 1L]
      if (is.null(curve)) y else y * curve[[g]]
    })
    blocks <- scheme$blocks
    if (is.null(blocks)) blocks <- list(seq_along(key))
    do.call(c, lapply(blocks, function(g) {
      y <- Reduce(`+`, at_length[g])
      dim(y) <- c(length(y), 1L)
      .opal_engine_product(scheme$rebin, y)[, 1L]
    }))
  })
}

# Patch 3 of 3: none in the engine. The female selectivity as an offset from the male curve
# is a linear map in front of the engine: female value = male value + offset. It is the
# "linear predictor" of DESIGN 5.5 (stage 5) in its smallest form; the engine reads
# `parameters` as before.
offset_link <- function(inputs, of = "a_female", from = "a_male", slots = 1:2) {
  v <- inputs$versions
  at <- function(name) {
    r <- inputs$version_values[inputs$version_values$version == v$version[v$name == name] &
                                 inputs$version_values$index %in% slots, ]
    r$position[order(r$index)]
  }
  list(female = at(of), male = at(from))
}
apply_offset <- function(parameters, link) {
  "[<-" <- ADoverload("[<-")
  parameters$par_sel[link$female] <- parameters$par_sel[link$male] + parameters$sel_offset
  parameters$sel_offset <- NULL
  parameters
}

original_curves <- ns$.opal_engine_curves
patch(".opal_engine_curves", by_partition_curves)
patch(".opal_composition_binned", by_partition_binned)

# 4. Models -----------------------------------------------------------------------------

objective <- function(inputs, link = NULL) function(p) {
  if (!is.null(link)) p <- apply_offset(p, link)
  ns$.opal_engine_objective(p, inputs)
}
# opal's .opal_engine_object() is not used: its two guards (.opal_engine_one_biology(),
# .opal_engine_youngest_spawning()) stop a model whose partitions differ.
tape <- function(inputs, link = NULL, parameters = inputs$parameters) {
  RTMB::MakeADFun(objective(inputs, link), parameters, map = inputs$map, silent = TRUE)
}

# The model with one partition that two identical sexes must equal: half of the fish of
# every age are females (sex ratio 0.5; opal's default for one partition is 1).
one_cfg <- base_config()
one_cfg$parameters$init[one_cfg$parameters$quantity == "sex_ratio"] <- 0.5
one <- add_sets(quiet(ns$.opal_engine_inputs(one_cfg)), one_cfg)

same_cfg <- two_sex_config(base_config())
same <- add_sets(quiet(ns$.opal_engine_inputs(same_cfg)), same_cfg)

cat("\nThe two tables that setup would add (two sexes, selectivity of fleet a by sex):\n")
cat("biology_sets: a row names the row of `biology` of each partition\n")
print(unname(same$biology_sets))
cat("selectivity_sets: a row names the selectivity version of each partition\n")
print(unname(same$selectivity_sets))
cat("\n")

# 5. Checks -----------------------------------------------------------------------------

# 5.1 Two identical sexes are the model with one partition.
value <- function(inputs, parameters = inputs$parameters) {
  ns$.opal_engine(parameters, inputs, keep_history = TRUE)
}
perturbed <- function(inputs, seed = 1) {
  set.seed(seed)
  p <- inputs$parameters
  for (name in c("log_B0", "rdev_y", "log_cpue_q", "log_lf_tau")) {
    p[[name]] <- p[[name]] + rnorm(length(p[[name]]), 0, 0.1)
  }
  p
}
# The same selectivity values for both sexes and both models: the versions of fleet a are
# a_female and a_male in one model and a in the other, so they are set by name.
set_selectivity <- function(inputs, p, name, value) {
  v <- inputs$versions
  r <- inputs$version_values[inputs$version_values$version %in% v$version[v$name %in% name], ]
  p$par_sel[r$position] <- value[r$index]
  p
}
slots <- c(-0.5, -0.3, 0, 0, 0, 0)
for (case in c("start", "perturbed")) {
  p1 <- if (case == "start") one$parameters else perturbed(one)
  p2 <- if (case == "start") same$parameters else perturbed(same)
  p1 <- set_selectivity(one, p1, "a", slots)
  p2 <- set_selectivity(same, p2, c("a_female", "a_male"), slots)
  # Without the priors: the model with two sexes has more versions, each with its priors.
  f1 <- sum(unlist(ns$.opal_engine_terms(p1, one))[-3])
  f2 <- sum(unlist(ns$.opal_engine_terms(p2, same))[-3])
  check(sprintf("identical sexes = one partition: objective (%s), relative difference", case),
        abs(f2 - f1) < 1e-10 * abs(f1), abs(f2 - f1) / abs(f1))
  w1 <- value(one, p1)
  w2 <- value(same, p2)
  d <- max(abs(w2$spawning_output / w1$spawning_output - 1),
           abs(w2$vulnerable / w1$vulnerable - 1),
           abs(apply(w2$numbers, c(1, 3), sum) / w1$numbers[, 1, ] - 1))
  check(sprintf("  spawning output, index quantity, numbers at age (%s)", case), d < 1e-10, d)
}

# 5.2 Sexes that differ: males with M 0.3 and L2 70; females selected by fleet a at larger
# sizes than males (offset 0.4 and 0.2 on the scale of the slots).
differ_cfg <- two_sex_config(base_config(), male_M = 0.3, male_L2 = 70)
differ <- add_sets(quiet(ns$.opal_engine_inputs(differ_cfg)), differ_cfg)
link <- offset_link(differ)
differ$parameters$sel_offset <- c(0.4, 0.2)
# The female slots are no longer parameters of their own.
differ$map$par_sel[link$female] <- NA
differ$map$par_sel <- factor(differ$map$par_sel)
start <- apply_offset(differ$parameters, link)
w <- value(differ, start)

# Unfished numbers by hand: R0 / 2 into each sex, then exp(-M) per year, M by sex.
M <- c(female = 0.2, male = 0.3)
by_hand <- sapply(M, function(m) {
  L <- exp(-m * 0:7)
  L[8] <- L[8] / (1 - exp(-m))
  w$R0 / 2 * L
})
d <- max(abs(w$numbers_unfished[, , 1] / by_hand - 1))
check("sexes differ: unfished numbers at age by sex against R0/2 x exp(-M_sex x age)", d < 1e-12, d)

# Spawning output is that of the females alone.
maturity <- w$biology[[1]]$spawning_potential[, 1]
d <- abs(w$spawning_output_unfished[1] / sum(by_hand[, "female"] * maturity) - 1)
check("  unfished spawning output = female numbers x maturity x fecundity", d < 1e-12, d)
check("  the male column of the spawning potential is 0",
      all(w$biology[[1]]$spawning_potential[, 2] == 0), 0)

# The index quantity of step 1 by hand, from opal's key and curve functions called apart:
# sum over sexes, ages and lengths of N key s (the index is in numbers), and the catch of
# fleet a in weight, N key s w u (R58: the weight of the selected fish).
bins <- differ$length_bins
by_sex <- function(sex) {
  g <- ns$.opal_engine_growth_at_age(differ$biology[sex, ], start, differ)
  key <- get_pla(bins$lower, bins$upper, g$length, g$sd)
  version <- differ$versions$version[differ$versions$name == c("a_female", "a_male")[sex]]
  s <- ns$.opal_engine_selectivity_curve(version, start, differ)
  # In the model's units (tonnes per thousand fish).
  weight <- differ$constants$lw_a * bins$mid^differ$constants$lw_b
  N1 <- w$numbers[, sex, 1]
  list(V = sum(N1 * as.vector(t(key) %*% s)), W = sum(N1 * as.vector(t(key) %*% (s * weight))),
       at_length = s * as.vector(key %*% N1))
}
hand <- lapply(1:2, by_sex)
d <- abs((w$vulnerable[1] - 1e-6) / (hand[[1]]$V + hand[[2]]$V) - 1)
check("  index quantity of step 1 against a sum by sex, age and length", d < 1e-12, d)
d <- abs(w$harvest_rate[1] * (hand[[1]]$W + hand[[2]]$W) / w$catch[1] - 1)
check("  catch in weight of fleet a, step 1, against the same sum with weight at length",
      d < 1e-9, d)

# The numbers of a year are conserved: fish at the start = catch + deaths + survivors.
taken <- Reduce(`+`, w$catch_at_age[differ$removals$event ==
                                      differ$removals$event[1]])
after <- (w$numbers[, , 1] - taken) * exp(-rep(M, each = 8))
aged <- rbind(after[1:6, ], after[7, ] + after[8, ])
d <- max(abs(w$numbers[2:8, , 2] / aged - 1))
check("  numbers of year 2 = (numbers of year 1 - catch) x exp(-M_sex), one year older", d < 1e-12, d)

# The gradient on the tape against central differences.
obj <- tape(differ, link)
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
k <- which(names(obj$par) == "sel_offset")
check("  the offset of the female selectivity has a gradient", all(abs(g[k]) > 1e-6), min(abs(g[k])))
fit <- nlminb(obj$par, obj$fn, obj$gr, control = list(iter.max = 500, eval.max = 1000))
check("  nlminb() runs on the two-sex model and lowers the objective",
      is.finite(fit$objective) && fit$objective < obj$fn(obj$par), fit$objective)

# 5.3 Joint sex-by-length compositions: a sample of fleet a becomes one multinomial over
# the bins of the females followed by those of the males. For identical sexes and a sample
# split in halves, the term differs from that of the sexes combined by a known constant.
joint <- function(inputs, fleet = "a") {
  r <- inputs$composition_records
  k <- which(r$fleet == fleet)
  obs <- lapply(seq_len(nrow(r)), function(i) {
    x <- inputs$comp_obs[r$obs_start[i]:r$obs_end[i]]
    if (i %in% k) c(x / 2, x / 2) else x
  })
  end <- cumsum(lengths(obs))
  r$obs_start <- as.integer(end - lengths(obs) + 1L)
  r$obs_end <- as.integer(end)
  constants <- ns$.opal_composition_constants(obs, r$n, r$distribution == "dirichlet")
  r$cells <- constants$cells
  r$log_norm <- constants$log_norm
  scheme <- inputs$schemes[[r$scheme[k[1L]]]]
  scheme$blocks <- list(1L, 2L)
  inputs$schemes <- c(inputs$schemes, list(scheme))
  r$scheme[k] <- length(inputs$schemes)
  inputs$composition_records <- r
  inputs$comp_obs <- unlist(obs)
  inputs
}
multinomial <- function(cfg) {
  cfg$likelihood$distribution[cfg$likelihood$component == "length_composition"] <- "multinomial"
  cfg$likelihood$add_to_comp[cfg$likelihood$component == "length_composition"] <- 0
  cfg
}
same_cfg <- multinomial(two_sex_config(base_config()))
combined <- add_sets(quiet(ns$.opal_engine_inputs(same_cfg)), same_cfg)
split <- joint(combined)
p <- set_selectivity(combined, combined$parameters, c("a_female", "a_male"), slots)
r <- combined$composition_records
k <- which(r$fleet == "a")
# -log density: n log 2 for the halved proportions, and the change of the constant.
expected <- sum(r$n[k] * log(2) - (split$composition_records$log_norm[k] - r$log_norm[k]))
found <- ns$.opal_engine_objective(p, split) - ns$.opal_engine_objective(p, combined)
check("joint sex-by-length sample: change of the objective against the known constant",
      abs(found - expected) < 1e-9 * abs(expected), abs(found - expected))

# With sexes that differ, the joint sample knows the sex ratio at length; the combined
# one does not. Its expected proportions by sex, against the sum by hand of 5.2.
split <- joint(differ)
e <- ns$.opal_composition_expected(split$composition_records, value(split, start), split)
p_joint <- e[[which(split$composition_records$fleet == "a")[1L]]]$p
a <- differ$composition_records$constant[1]
p_hand <- c(hand[[1]]$at_length, hand[[2]]$at_length)
p_hand <- (p_hand / sum(p_hand) + a) / (1 + length(p_hand) * a)
d <- max(abs(p_joint - p_hand))
check("  expected proportions by sex and length against the sum by hand", d < 1e-12, d)
cat(sprintf("  expected share of females in the sample of fleet a, step 1: %.3f\n",
            sum(p_joint[1:9])))

# 5.4 What two sexes cost: operations on the tape, same code, one and two partitions.
ops <- function(inputs, link = NULL) {
  f <- RTMB::MakeTape(function(x) {
    p <- relist(x, inputs$parameters)
    objective(inputs, link)(p)
  }, unlist(inputs$parameters))
  nrow(f$data.frame())
}
size <- c(one = ops(one), identical_sexes = ops(same), sexes_differ = ops(differ, link))
cat("\nOperations on the tape (every parameter free):\n")
print(size)
check("the tape of two sexes is at most 2.5 times that of one", size[["sexes_differ"]] <
        2.5 * size[["one"]], size[["sexes_differ"]] / size[["one"]])

write.csv(do.call(rbind, results), "results.csv", row.names = FALSE)
cat("\nAll checks passed. Results are in results.csv.\n")
