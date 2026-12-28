of <- function(names, f) structure(f, of = names)
spec <- "test-spec-300-likelihoods.R"
none <- function(name) of(name, function() NULL)
deviations <- "get_recruitment_prior"
terms <- ".opal_normal_terms"
last <- "-sum(dnorm(x = rdev, mean = 0, sd = sigma_r, log = TRUE))"
draw <- "RTMB::dnorm(x, mean, sd/sqrt(.opal_drawn_lambda(lambda)), log = TRUE)"
dev <- function(mean = "0", sd = "sigma_r") of(deviations, function() {
  edit(deviations, last, sprintf("{ n <- length(rdev); -sum(dnorm(x = rdev, mean = %s, sd = %s, log = TRUE)) }", mean, sd))
})
# A term whose draws are changed together: `f` of n standard normals.
dev_draws <- function(f) of(deviations, function() {
  edit(deviations, last, sprintf(
    "{ if (inherits(rdev, 'simref')) { n <- length(rdev); z <- stats::rnorm(n); rdev[] <- sigma_r * (%s); return(0) }; %s }", f, last))
})
ind <- function(mean = "mean", sd = "sd") of(terms, function() {
  edit(terms, draw, sprintf("{ n <- length(x); RTMB::dnorm(x, %s, %s, log = TRUE) }", mean, sd))
})
ind_draws <- function(f) of(terms, function() {
  edit(terms, draw, sprintf("{ n <- length(x); z <- stats::rnorm(n); x[] <- mean + sd * (%s) }", f))
})
size <- ".opal_drawn_size"
sized <- function(body) of(size, function() put(size, eval(parse(text = paste("function(sample) {", body, "}")), ns)))
residuals <- ".opal_composition_residuals"
points <- function(to) of(residuals, function() edit(residuals, "u[draws] <- stats::runif(sum(draws))", to))
before <- ".opal_given_before"
given <- "as.numeric(seq_len(n) < table$cell[i])"
at <- "expected(object$env$parList(par = object$env$last.par)[names(parameters)])"
keep <- function(to) of(before, function() edit(before, given, to))
mode <- function(to) of(before, function() edit(before, at, to))
past <- list(
  none = none(before),
  start = mode("expected(parameters)"),
  all_data = keep("rep(1, n)"),
  own_bin_too = keep("as.numeric(seq_len(n) <= table$cell[i])"),
  own_sample_too = keep("as.numeric(seq_len(n) <= r$obs_end[j[i]])"),
  own_sample_only = keep("as.numeric(seq_len(n) < table$cell[i] & seq_len(n) >= r$obs_start[j[i]])"),
  earlier_samples_only = keep("as.numeric(seq_len(n) < r$obs_start[j[i]])"),
  nothing_given = keep("rep(0, n)"),
  last_bin_for_all = of(before, function() edit(before, given, "as.numeric(seq_len(n) < max(table$cell[k]))")),
  one_bin_late = of(before, function() edit(before, "p[[j[i]]][, table$bin[i]] <- at$p[[j[i]]]",
    "{ p[[j[i]]][, table$bin[i]] <- (mutant_state$p %||% at$p)[[j[i]]]; mutant_state$p <- at$p }")),
  limit_1e_5 = of(residuals, function() edit(residuals, "$of < 1e-04", "$of < 1e-05")),
  limit_1e_3 = of(residuals, function() edit(residuals, "$of < 1e-04", "$of < 1e-03")),
  rule_on_after = of(residuals, function() edit(residuals, "$of < 1e-04", "$after < 1e-04")),
  rule_without_n = of(residuals, function() edit(residuals, "r$n[j[i]] * .opal_bin_shapes", ".opal_bin_shapes")),
  no_rule = of(residuals, function() edit(residuals, "$of < 1e-04", "$of < 0")))
in_year <- function(years) mode(sprintf(
  "if (r$year[j[i]] %%in%% c(%s)) expected(parameters) else %s", paste(years, collapse = ","), at))
element <- function(k) mode(sprintf(
  "{ q <- object$env$parList(par = object$env$last.par)[names(parameters)]; q$rdev_y[%d] <- parameters$rdev_y[%d]; expected(q) }", k, k))
start_only <- c(past["none"], past["start"], list(
  start_2001 = in_year(2001), start_2002 = in_year(2002), start_2003 = in_year(2003),
  start_2004 = in_year(2004), start_2005 = in_year(2005), start_2001_2002 = in_year(2001:2002),
  start_all_but_2002 = in_year(c(2001, 2003:2005)),
  start_2001_2003_2004 = in_year(c(2001, 2003, 2004)),
  rdev_1 = element(1), rdev_2 = element(2), rdev_4 = element(4), rdev_5 = element(5),
  halfway = mode("{ q <- object$env$parList(par = object$env$last.par)[names(parameters)]; q$rdev_y <- (q$rdev_y + parameters$rdev_y) / 2; expected(q) }"),
  first_bin_only = mode(sprintf("if (table$bin[i] == 1) expected(parameters) else %s", at)),
  first_call_only = mode(sprintf("if (i == k[1]) expected(parameters) else %s", at)),
  last_call_only = mode(sprintf("if (i == k[length(k)]) expected(parameters) else %s", at))))
objective <- list(file = "test-engine-objective.R",
  test = "the random effects given to the composition residuals are only a start", mutants = start_only)
drawn <- ".opal_drawn_lambda"
weights <- list(
  none = none(drawn),
  ignored = of(drawn, function() put(drawn, function(lambda) 1 + 0 * lambda)),
  squared = of(drawn, function() put(drawn, function(lambda) ifelse(lambda == 0, 1, lambda^2))),
  first_ignored = of(drawn, function() put(drawn, function(lambda) replace(ifelse(lambda == 0, 1, lambda), 1, 1))),
  last_ignored = of(drawn, function() put(drawn, function(lambda) replace(ifelse(lambda == 0, 1, lambda), length(lambda), 1))),
  zero_as_tiny = of(drawn, function() put(drawn, function(lambda) pmax(lambda, 1e-6))),
  no_warning_dev = of(".opal_deviation_term", function() edit(".opal_deviation_term", "if (lambda == 0) {", "if (FALSE) {")),
  no_warning_index = of(".opal_index_terms", function() edit(".opal_index_terms", "any(r$lambda == 0)", "FALSE")))
sets <- list(
  deviations = list(file = spec, test = "simulation of deviations and index values", mutants = list(
    none = none(deviations),
    dev_variance_as_sd = dev(sd = "sigma_r^2"),
    dev_sd_10pc = dev(sd = "sigma_r * 1.1"),
    dev_bias = dev(mean = "-sigma_r^2 / 2"),
    dev_sd_over_root_n = dev(sd = "sigma_r / sqrt(n)"),
    dev_first_half_sd = dev(sd = "sigma_r * c(0.5, rep(1, n - 1))"),
    dev_last_half_sd = dev(sd = "sigma_r * c(rep(1, n - 1), 0.5)"),
    dev_first_biased = dev(mean = "c(-sigma_r^2 / 2, rep(0, n - 1))"),
    dev_last_biased = dev(mean = "c(rep(0, n - 1), 1) * (-sigma_r^2 / 2)"),
    dev_first_not_drawn = dev_draws("c(0, z[-1])"),
    dev_sum_to_zero = dev_draws("z - mean(z)"),
    dev_scaled_to_sd = dev_draws("z / sqrt(mean(z^2))"),
    dev_one_for_all = dev_draws("rep(z[1], n)"),
    dev_recycled_2 = dev_draws("rep_len(z[1:2], n)"),
    dev_random_walk = dev_draws("cumsum(z)"),
    dev_ar1 = dev_draws("as.numeric(stats::filter(z, 0.5, 'recursive'))"),
    dev_antithetic = dev_draws("z * 0 + c(z[seq_len(ceiling(n / 2))], -z[seq_len(floor(n / 2))])"),
    ind_no_tau = of(".opal_index_expected", function() edit(".opal_index_expected", "sqrt(r$sd_log^2 + tau^2)", "r$sd_log")),
    ind_tau_added = of(".opal_index_expected", function() edit(".opal_index_expected", "sqrt(r$sd_log^2 + tau^2)", "r$sd_log + tau")),
    ind_bias = ind(mean = "mean - sd^2 / 2"),
    ind_first_sd_for_all = ind(sd = "sd[1]"),
    ind_mean_sd_for_all = ind(sd = "mean(sd)"),
    ind_sd_reversed = ind(sd = "rev(sd)"),
    ind_sd_next = ind(sd = "sd[c(2:n, 1)]"),
    ind_first_half_sd = ind(sd = "sd * c(0.5, rep(1, n - 1))"),
    ind_last_half_sd = ind(sd = "sd * c(rep(1, n - 1), 0.5)"),
    ind_last_shifted = ind(mean = "mean + c(rep(0, n - 1), 0.1)"),
    ind_sum_to_zero = ind_draws("z - mean(z)"),
    ind_one_for_all = ind_draws("rep(z[1], n)"),
    ind_mean_for_all = ind(mean = "rep(mean(mean), n)"),
    ind_centred = of(".opal_index_expected", function() edit(".opal_index_expected", "if (centred)", "if (TRUE)")))),
  total = list(file = spec, test = "the mean total over a set of samples is the sum of the sizes", mutants = list(
    none = none(size),
    nearest = sized("floor(sample$n + 0.5)"),
    always_up = sized("ceiling(sample$n)"),
    down = sized("floor(sample$n)"),
    inverted = sized("n <- sample$n; floor(n) + (stats::runif(1L) > n - floor(n))"),
    not_rounded_dm_down = of(".opal_composition_likelihoods", function() {
      l <- get(".opal_composition_likelihoods", ns)
      f <- l$dirichlet_multinomial$density
      l$dirichlet_multinomial$density <- eval(parse(text = sub(".opal_drawn_size(sample)", "floor(sample$n)",
        paste(deparse(f), collapse = "\n"), fixed = TRUE)), ns)
      put(".opal_composition_likelihoods", l)
    }),
    one_number_for_set = sized("if (sample$n == 0.3) mutant_state$u <- stats::runif(1L); n <- sample$n; floor(n) + ((mutant_state$u %||% 0.5) < n - floor(n))"),
    one_number_ever = sized("if (is.null(mutant_state$u)) mutant_state$u <- stats::runif(1L); n <- sample$n; floor(n) + (mutant_state$u < n - floor(n))"),
    size_of_the_one_before = sized("n <- mutant_state$n %||% sample$n; mutant_state$n <- sample$n; floor(n) + (stats::runif(1L) < n - floor(n))"),
    remainder_carried = sized("n <- sample$n + (mutant_state$r %||% 0); mutant_state$r <- n - floor(n); floor(n)"),
    remainder_to_next_down = sized("n <- sample$n; if (isTRUE(mutant_state$up)) { mutant_state$up <- FALSE; return(floor(n)) }; x <- floor(n) + (stats::runif(1L) < n - floor(n)); mutant_state$up <- x > n; x"),
    # New with each model: .opal_composition_terms() is called without simulation when it is made.
    first_of_model_down = of(c(size, ".opal_composition_terms"), function() {
      edit(".opal_composition_terms", "r <- inputs$composition_records", "r <- inputs$composition_records; if (!inherits(comp_obs, 'simref')) mutant_state$calls <- 0")
      put(size, eval(parse(text = "function(sample) { mutant_state$calls <- mutant_state$calls + 1; n <- sample$n; if (mutant_state$calls <= 5) return(floor(n)); floor(n) + (stats::runif(1L) < n - floor(n)) }"), ns))
    }),
    fixed_per_model = of(c(size, ".opal_composition_terms"), function() {
      edit(".opal_composition_terms", "r <- inputs$composition_records", "r <- inputs$composition_records; if (!inherits(comp_obs, 'simref')) mutant_state$x <- list()")
      put(size, eval(parse(text = "function(sample) { k <- format(sample$n); n <- sample$n; if (is.null(mutant_state$x[[k]])) mutant_state$x[[k]] <- floor(n) + (stats::runif(1L) < n - floor(n)); mutant_state$x[[k]] }"), ns))
    }))),
  normal = list(file = spec, test = "residuals of simulated data are standard normal in mean", mutants = list(
    none = none(residuals),
    middle = points("NULL"),
    upper_end = points("u[draws] <- stats::runif(sum(draws))^0.8"),
    one_for_call = points("u[draws] <- stats::runif(1)"),
    recycled_2 = points("u[draws] <- rep_len(stats::runif(2), sum(draws))"),
    recycled_20 = points("u[draws] <- rep_len(stats::runif(20), sum(draws))"),
    recycled_100 = points("u[draws] <- rep_len(stats::runif(100), sum(draws))"),
    recycled_500 = points("u[draws] <- rep_len(stats::runif(500), sum(draws))"),
    same_for_both_bins = points("{ v <- stats::runif(nrow(r)); u[draws] <- v[j[draws]] }"),
    seed_in_call = points("{ set.seed(1); u[draws] <- stats::runif(sum(draws)) }"),
    first_100_middle = points("{ v <- stats::runif(sum(draws)); v[1:100] <- 0.5; u[draws] <- v }"),
    first_1000_middle = points("{ v <- stats::runif(sum(draws)); v[1:1000] <- 0.5; u[draws] <- v }"),
    first_1000_low = points("{ v <- stats::runif(sum(draws)); v[1:1000] <- 0.01; u[draws] <- v }"),
    sorted = points("u[draws] <- sort(stats::runif(sum(draws)))"),
    draw_over_calls = points("{ if (is.null(mutant_state$v)) mutant_state$v <- stats::runif(4000); u[draws] <- rep_len(mutant_state$v, sum(draws)) }"),
    centred = of(residuals, function() edit(residuals, "z <- .opal_tail_residual(logs, u[k])", "{ z <- .opal_tail_residual(logs, u[k]); z <- z - mean(z) + 0.1 }")),
    theta_10pc = of(residuals, function() edit(residuals, "p[[s]], theta[[s]], r$n[s])", "p[[s]], theta[[s]] * 0.8, r$n[s])")),
    range_down = of(".opal_tail_residual", function() edit(".opal_tail_residual", "log1p(-u)", "log1p(-u / 2)")))),
  blank = list(file = spec, test = "a bin that is all but empty stays blank, whatever comes later", mutants = past),
  later = list(file = "test-engine-predict.R", test = "a later sample does not decide which Dirichlet bins have a residual", mutants = past),
  # Without RTMB's integrals, which take the time: only the reasons are compared.
  start_reasons = c(objective, list(always = function() put(".opal_predict_compositions", function(...) function(k) {
    data.frame(below = rep(log(0.5), length(k)), at = -Inf, above = log(0.5), reason = "")
  }))),
  start = objective,
  # Tests that were not changed: do they notice what a shortened one lost?
  seven = list(file = spec, test = "a later sample neither blanks a Dirichlet bin nor changes it", mutants = past),
  bins_too = list(file = "test-engine-predict.R", test = "bins of the same sample count too", mutants = past),
  # Other tests that use the changed helpers.
  weights = list(file = spec, test = "weights, normal terms: the simulation of SD / sqrt(lambda)", mutants = weights),
  weight_0 = list(file = spec, test = "weight 0: no residual, an unweighted draw with a warning", mutants = weights))
sets$later$file <- "test-engine-predict.R"
