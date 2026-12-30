# Prototype 03: catch pulses and observations inside a step, each with the biology of its
# time. A SKETCH, NOT CODE FOR OPAL.
#
# Question: an annual model whose fleets fish at 0.25 and 0.75 of the year, with an index at
# 0.5 and samples at the time of each catch. The new engine (opal 001a894f) already places
# those events and the mortality between them; it reads growth at the start of the step for
# all of them. What has to change so that each event has the lengths and weights of its own
# time (DESIGN stage 5, "biology timing"), and what does that cost?
#
# Method: opal's verbs write the timing, opal's builder makes the inputs, and the engine is
# opal's own. Setup's part is done by `biology_by_fraction()`. Six expressions in four of
# opal's functions are edited in memory by `edit()`; they are the result. See README.md.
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

# Replaces one expression in a function of opal, in memory and for this session. It stops
# unless the text is there exactly once, so the list of edits below is exact.
edits <- character()
edit <- function(name, from, to) {
  f <- get(name, ns)
  text <- paste(deparse(f, width.cutoff = 500L), collapse = "\n")
  if (lengths(regmatches(text, gregexpr(from, text, fixed = TRUE))) != 1L) {
    stop("edit of ", name, ": the text is not there exactly once: ", from, call. = FALSE)
  }
  g <- eval(parse(text = sub(from, to, text, fixed = TRUE)), ns)
  environment(g) <- ns
  unlockBinding(name, ns)
  assign(name, g, ns)
  lockBinding(name, ns)
  edits <<- c(edits, sprintf("%-28s %s  ->  %s", name, from, to))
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

# Fleet a fishes at 0.25 of the year and fleet b at 0.75; each is sampled when it fishes; the
# index is at 0.5. All with opal's verb.
cfg <- base_config()
cfg <- quiet(timing(cfg, "catch", "a", fraction = 0.25))
cfg <- quiet(timing(cfg, "catch", "b", fraction = 0.75))
cfg <- quiet(timing(cfg, "composition", "a", fraction = 0.25))
cfg <- quiet(timing(cfg, "composition", "b", fraction = 0.75))
cfg <- quiet(timing(cfg, "index", "cpue", fraction = 0.5))
x0 <- quiet(ns$.opal_engine_inputs(cfg))
cat("The events of step 1, as opal's builder makes them:\n")
print(x0$events[x0$events$step == 1, c("event", "fraction", "fraction_end", "kind", "ref", "biology")],
      row.names = FALSE)

# opal as it is: every event reads the biology of the start of the step.
at_start <- list(terms = unlist(ns$.opal_engine_terms(x0$parameters, x0)),
                 value = ns$.opal_engine(x0$parameters, x0, keep_history = TRUE))

# 2. What setup would write -----------------------------------------------------------------

# A row of `biology` for every fraction of a step at which an event reads lengths or weights
# (the table has the column `fraction`; the builder fills it with 0), and the row of each
# event and record. Spawning is at the end of the step, after ageing: the row of fraction 0.
biology_by_fraction <- function(x) {
  e <- x$events
  reads <- e$kind %in% c("index", "snapshot", "removal")
  fractions <- sort(unique(c(0, e$fraction[reads])))
  rows <- x$biology[rep(1L, length(fractions)), ]
  rows$biology <- seq_along(fractions)
  rows$fraction <- fractions
  rownames(rows) <- NULL
  x$biology <- rows
  x$events$biology[reads] <- match(e$fraction[reads], fractions)
  a <- x$accumulators
  x$composition_records$biology <- x$events$biology[match(a$open, e$event)][
    x$composition_records$accumulator]
  x
}

# 3. The edits: what the engine has to learn ------------------------------------------------

# Growth is read at the age of the class plus the fraction of the step (ages are counted in
# steps here), and four names under which a curve is kept for reuse get the fraction.
edit(".opal_engine_growth_curve", "paste(\"growth\", row$growth)",
     "paste(\"growth\", row$growth, row$fraction)")
edit(".opal_engine_growth_curve", "o$first_growth_age + seq_len(o$n_age) - 1",
     "o$first_growth_age + seq_len(o$n_age) - 1 + row$fraction")
edit(".opal_engine_growth_at_age", "o$first_growth_age + seq_len(o$n_age) - 1",
     "o$first_growth_age + seq_len(o$n_age) - 1 + row$fraction")
edit(".opal_engine_mean_at_age", "row$growth, row$growth_variability)",
     "row$growth, row$growth_variability, row$fraction)")
edit(".opal_engine_curves", "paste(rows$growth, rows$growth_variability)",
     "paste(rows$growth, rows$growth_variability, rows$fraction)")
edit(".opal_engine_curves", "c(\"growth\", \"growth_variability\", \"weight\", \"length_weight\")",
     "c(\"growth\", \"growth_variability\", \"weight\", \"length_weight\", \"fraction\")")
cat("\nThe edits to opal's functions (R/engine-curves.R):\n")
cat(edits, sep = "\n")
cat("\n")

x <- biology_by_fraction(x0)
value <- function(x, p = x$parameters) ns$.opal_engine(p, x, keep_history = TRUE)
terms <- function(x, p = x$parameters) unlist(ns$.opal_engine_terms(p, x))

# 4. Checks -------------------------------------------------------------------------------

# 4.1 The edits change nothing in a model whose rows are all at fraction 0.
d <- max(abs(terms(x0) - at_start$terms))
check("rows at fraction 0 only: the edited engine gives opal's objective terms", d == 0, d)

# 4.2 Mean length at age by hand: von Bertalanffy at the age of the class plus the fraction.
w <- value(x)
vb <- function(age) 20 + (80 - 20) * (1 - exp(-0.3 * (age - 1))) / (1 - exp(-0.3 * (5 - 1)))
d <- max(abs(sapply(seq_len(nrow(x$biology)), function(b) {
  w$biology[[b]]$length / vb(1:8 + x$biology$fraction[b]) - 1
})))
check("mean length at age of each row against the curve at age + fraction, by hand", d < 1e-12, d)

# A known limit: the end of a step is the start of the next age class.
x_end <- x
x_end$biology$fraction[2] <- 1
w_end <- value(x_end)
d <- max(abs(w_end$biology[[2]]$length[1:7] / w$biology[[1]]$length[2:8] - 1),
         abs(w_end$biology[[2]]$sd[1:7] / w$biology[[1]]$sd[2:8] - 1))
check("a row at fraction 1 has the length and SD at age of the next class at fraction 0", d < 1e-12, d)

# 4.3 The numbers through step 1 by hand: a quarter of the year's M, the catch of fleet a,
# half, the catch of fleet b, a quarter; then one year older.
M <- 0.2
event_of <- function(fleet) x$removals$event[x$removals$fleet == fleet][1]
taken <- function(fleet) w$catch_at_age[[which(x$removals$fleet == fleet)[1]]]
N <- w$numbers[, 1, 1]
N_a <- N * exp(-0.25 * M)
N_index <- (N_a - taken("a")) * exp(-0.25 * M)
N_b <- N_index * exp(-0.25 * M)
after <- (N_b - taken("b")) * exp(-0.25 * M)
d <- max(abs(w$numbers[2:8, 1, 2] / c(after[1:6], after[7] + after[8]) - 1))
check("numbers of year 2 against the events of year 1 by hand", d < 1e-12, d)

# 4.4 The index at 0.5 and the catch of fleet b at 0.75 by hand, from opal's key function
# with the hand-made lengths.
bins <- x$length_bins
key_at <- function(fraction) {
  b <- match(fraction, x$biology$fraction)
  get_pla(bins$lower, bins$upper, vb(1:8 + fraction), w$biology[[b]]$sd)
}
curve <- function(fleet) {
  v <- x$versions$version[x$versions$name == fleet & x$versions$quantity == "selectivity_length"]
  ns$.opal_engine_selectivity_curve(v, x$parameters, x)
}
weight <- x$constants$lw_a * bins$mid^x$constants$lw_b
by_hand <- sum(N_index * as.vector(t(key_at(0.5)) %*% curve("a")))
d <- abs((w$vulnerable[1] - 1e-6) / by_hand - 1)
check("index quantity of year 1, at 0.5, by hand with the lengths of 0.5", d < 1e-10, d)
k <- which(x$removals$fleet == "b")[1]
by_hand <- sum(taken("b") * as.vector(t(key_at(0.75)) %*% (curve("b") * weight)) /
                 as.vector(t(key_at(0.75)) %*% curve("b")))
d <- abs(w$catch[k] / by_hand - 1)
check("catch in weight of fleet b, at 0.75, by hand with the weights of 0.75", d < 1e-10, d)
check("  and it is the catch asked for (100 t)", abs(w$catch[k] / 100 - 1) < 1e-6,
      abs(w$catch[k] / 100 - 1))

# 4.5 What the timing of the biology is worth in this model.
mean_length <- function(w, x, fleet) {
  i <- which(x$composition_records$fleet == fleet)[1]
  p <- ns$.opal_composition_expected(x$composition_records, w, x)[[i]]$p
  sum(p * bins$mid)
}
cat(sprintf("  expected mean length of the sample of fleet b, year 1: %.2f cm with the lengths of 0.75, %.2f cm with those of the start\n",
            mean_length(w, x, "b"), mean_length(at_start$value, x0, "b")))
cat(sprintf("  fish taken by fleet b in year 1 for its 100 t: %.1f thousand, against %.1f\n",
            sum(taken("b")), sum(at_start$value$catch_at_age[[k]])))
cat(sprintf("  spawning output at the end: %.1f, against %.1f; objective %.2f, against %.2f\n",
            w$spawning_output[13], at_start$value$spawning_output[13], sum(terms(x)),
            sum(at_start$terms)))
d <- abs(mean_length(w, x, "b") - mean_length(at_start$value, x0, "b"))
check("the expected mean length of fleet b moves by more than 1 cm", d > 1, d)

# 4.6 The gradient, growth parameters free.
free <- x$map[setdiff(names(x$map), c("log_L1", "log_L2", "log_k", "log_CV1", "log_CV2"))]
obj <- RTMB::MakeADFun(function(p) ns$.opal_engine_objective(p, x), x$parameters, map = free,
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
check(sprintf("gradient on the tape against central differences (%d parameters, growth free)",
              length(g)), d < 1e-6 && all(c("log_L2", "log_k", "log_CV2") %in% names(obj$par)), d)

# 4.7 A fleet with two pulses in a step (40% of its catch at 0.25, 60% at 0.75) and one
# sample for both: opal's builder writes it, and the engine weights the lengths of each
# pulse by its catch.
cfg2 <- quiet(timing(base_config(), "catch", "a", fraction = c(0.25, 0.75), share = c(0.4, 0.6)))
x2 <- biology_by_fraction(quiet(ns$.opal_engine_inputs(cfg2)))
check("two pulses of one fleet in a step: the two removals read different biology rows",
      length(unique(x2$events$biology[match(x2$removals$event[x2$removals$fleet == "a"][1:2],
                                            x2$events$event)])) == 2, 2)
f2 <- try(ns$.opal_engine_objective(x2$parameters, x2), silent = TRUE)
cat("  the objective of that model:", if (inherits(f2, "try-error")) {
  paste("ERROR:", conditionMessage(attr(f2, "condition")))
} else format(f2), "\n")
# The sample is the sum over the two pulses of catch at age, but its record names one
# biology row, so one key turns both into lengths: that of the first pulse.
r <- x2$composition_records[x2$composition_records$fleet == "a", ][1, ]
cat(sprintf("  its sample covers events %d to %d and names biology row %d only\n",
            x2$accumulators$open[r$accumulator], x2$accumulators$close[r$accumulator], r$biology))

# 4.8 What it costs: operations on the tape by the number of times at which biology is read.
ops <- function(x) {
  nrow(RTMB::MakeTape(function(v) ns$.opal_engine_objective(relist(v, x$parameters), x),
                      unlist(x$parameters))$data.frame())
}
# Twelve times: every year's index and samples in their own month.
many <- function() {
  cfg <- base_config()
  x <- quiet(ns$.opal_engine_inputs(cfg))
  x <- biology_by_fraction(x)
  fractions <- (0:11) / 12
  x$biology <- x$biology[rep(1L, 12L), ]
  x$biology$biology <- 1:12
  x$biology$fraction <- fractions
  reads <- which(x$events$kind %in% c("index", "snapshot"))
  x$events$biology[reads] <- (x$events$step[reads] + x$events$ref[reads]) %% 12L + 1L
  x$composition_records$biology <- x$events$biology[match(x$accumulators$open, x$events$event)][
    x$composition_records$accumulator]
  x
}
size <- c(start_only = ops(x0), three_times = ops(x), twelve_times = ops(many()))
cat("\nOperations on the tape by the number of times in the step at which biology is read:\n")
print(size)
check("three times cost less than twice one time", size[[2]] < 2 * size[[1]], size[[2]] / size[[1]])

write.csv(do.call(rbind, results), "results.csv", row.names = FALSE)
writeLines(edits, "edits.txt")
cat("\nAll checks passed. Results are in results.csv, the edits in edits.txt.\n")
