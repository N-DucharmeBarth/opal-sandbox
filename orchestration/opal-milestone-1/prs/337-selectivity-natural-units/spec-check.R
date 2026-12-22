# spec-check.R: checks the #337 selectivity addendum (CONFIG-SPEC 5.12a).
# Not package code. Run from outside the repository root:
#   OPAL_DIR=/home/user/opal Rscript --no-init-file spec-check.R
#
# natural -> engine slot -> natural round trips of every slot of the three
# forms on several grids, comparison with the engine's curves, the starts of
# the data-derived defaults, and the numbers for the open questions.
suppressMessages(pkgload::load_all(Sys.getenv("OPAL_DIR", "/home/user/opal"), quiet = TRUE))

# ---- the conversions of the spec (grid x in the engine's units, k = table units per engine unit)
# k = 1 for length (cm); k = dt for age (engine ages count steps). All conversions are done on the
# grid in table units, xn = x * k, so mu and sd below are in table units.
nat_names <- list(
  logistic = c("l50", "l95_minus_l50", "unused_3", "unused_4", "unused_5", "unused_6"),
  double_normal = c("peak", "plateau_fraction", "ascending_width", "descending_width", "start", "end"),
  double_richards = c("ascending_l50", "ascending_l95_minus_l50", "ascending_shape", "descending_offset",
                      "descending_l05_minus_l50", "descending_shape"))
logit <- function(p) log(p) - log1p(-p)   # stable forms (spec: engine values that do not invert)
expit <- function(z) plogis(z)

to_engine <- function(form, nat, x, k = 1) {
  xn <- x * k; mu <- mean(xn); s <- sd(xn)
  switch(form,
    logistic = c((nat[1] - mu) / s, log(nat[2] / s), nat[3:6]),
    double_normal = {
      room <- 0.99 * xn[length(xn)] - nat[1] - (xn[2] - xn[1])
      stopifnot(room > 0)
      c((nat[1] - mu) / s, logit(nat[2]), 2 * log(nat[3] / s) - log(log(2)),
        2 * log(nat[4] / s) - log(log(2)), logit(nat[5]), logit(nat[6]))
    },
    double_richards = c((nat[1] - mu) / s, log(nat[2] / s), log(nat[3]), log(nat[4] / s),
                        log(nat[5] / s), log(nat[6])))
}
to_natural <- function(form, par, x, k = 1) {
  xn <- x * k; mu <- mean(xn); s <- sd(xn)
  switch(form,
    logistic = c(mu + par[1] * s, exp(par[2]) * s, par[3:6]),
    double_normal = c(mu + par[1] * s, expit(par[2]),
                      sqrt(log(2) * exp(par[3])) * s, sqrt(log(2) * exp(par[4])) * s,
                      expit(par[5]), expit(par[6])),
    double_richards = c(mu + par[1] * s, exp(par[2]) * s, exp(par[3]), exp(par[4]) * s,
                        exp(par[5]) * s, exp(par[6])))
}
# the engine's plateau end in table units (derived, reported, never a slot)
dn_peak2 <- function(nat, x, k = 1) {
  xn <- x * k; bw <- xn[2] - xn[1]
  nat[1] + bw + (0.99 * xn[length(xn)] - nat[1] - bw) * nat[2]
}

# ---- grids
io_len <- io_yft_data$len_mid                       # 12.5 ... 202.5 by 5 cm
grids <- list(
  io_yft_5cm = list(x = io_len, k = 1, forms = names(nat_names)),
  uniform_2cm_offset = list(x = seq(31, 149, by = 2), k = 1, forms = names(nat_names)),
  nonuniform_len = list(x = c(10, 14, 19, 25, 32, 40, 50, 62, 77, 95, 118, 150, 190), k = 1,
                        forms = c("logistic", "double_richards")),   # double normal needs equal spacing
  age_dt_025 = list(x = 1:40, k = 0.25, forms = names(nat_names)),  # ages 0.25-10 yr, engine steps
  age_dt_05 = list(x = 1:20, k = 0.5, forms = names(nat_names)))

# natural test values, in table units, chosen per grid from its range
test_values <- function(form, x, k) {
  xn <- x * k; r <- range(xn); mu <- mean(xn); s <- sd(xn); bw <- xn[2] - xn[1]
  switch(form,
    logistic = list(c(mu, 0.2 * s, 0, 0, 0, 0),
                    c(r[1] + 0.2 * diff(r), 0.05 * diff(r), 0, 0, 0, 0),
                    c(r[2], 2 * s, 0, 0, 0, 0)),   # an L50 at the largest bin: allowed
    double_normal = list(c(mu, 0.1, 0.25 * diff(r), 0.1 * diff(r), 1e-4, 0.3),
                         c(r[1] + 0.3 * diff(r), 0.5, 0.1 * diff(r), 0.3 * diff(r), 0.05, 0.9),
                         c(r[1] + 0.6 * diff(r), 0.9, 0.2 * diff(r), 0.05 * diff(r), 0.5, 1e-3)),
    double_richards = list(c(mu, 0.1 * diff(r), 1, 0.25 * diff(r), 0.1 * diff(r), 1),
                           c(r[1] + 0.25 * diff(r), 0.05 * diff(r), 0.5, 0.2 * diff(r), 0.08 * diff(r), 3),
                           c(mu - 0.1 * diff(r), 0.2 * diff(r), 2.5, 0.05 * diff(r), 0.03 * diff(r), 0.2)))
}

rows <- list()
for (g in names(grids)) for (form in grids[[g]]$forms) {
  x <- grids[[g]]$x; k <- grids[[g]]$k
  for (nat in test_values(form, x, k)) {
    # natural -> engine -> natural
    eng <- to_engine(form, nat, x, k); back <- to_natural(form, eng, x, k)
    rt_nat <- max(abs(back - nat) / pmax(abs(nat), 1))
    # engine -> natural -> engine (slot values, including the unused ones)
    eng2 <- to_engine(form, back, x, k); rt_eng <- max(abs(eng2 - eng))
    rows[[length(rows) + 1]] <- data.frame(grid = g, form = form, kind = "round trip",
                                           max_rel_err = max(rt_nat, rt_eng))
  }
}

# ---- engine curve checks (grids with a point at the stated value)
curve_err <- list()
for (g in c("io_yft_5cm", "uniform_2cm_offset")) {
  x <- grids[[g]]$x; mu <- mean(x); s <- sd(x); bw <- x[2] - x[1]
  # logistic: 50% at l50, 95% at l50 + width, tested against the closed form on the grid and at the points
  nat <- c(x[12], 4 * bw, 0, 0, 0, 0); eng <- to_engine("logistic", nat, x)
  curve_err[[length(curve_err) + 1]] <- data.frame(grid = g, form = "logistic",
    kind = "sel(l50)=0.5, sel(l50+w)=0.95",
    max_rel_err = max(abs(sel_logistic(x, eng)[12] - 0.5),
                      abs(sel_logistic(x, eng)[16] - 0.95)))
  # double normal: peak at a grid point (sel at the peak is the maximum), raw Gaussian 0.5 at
  # `ascending_width` below the peak and at `descending_width` above peak2
  pk <- x[15]; aw <- 4 * bw; dw <- 5 * bw
  nat <- c(pk, 0.3, aw, dw, 1e-6, 1e-6); eng <- to_engine("double_normal", nat, x)
  sel <- sel_double_normal(x, eng)
  p2 <- dn_peak2(nat, x)
  i_p2 <- which.min(abs(x - (p2 + dw)))
  # peak2 + dw is generally off the grid: interpolate the engine curve linearly there
  at <- function(v) approx(x, sel, xout = v)$y
  curve_err[[length(curve_err) + 1]] <- data.frame(grid = g, form = "double_normal",
    kind = "peak = argmax; 0.5 at peak-aw and peak2+dw (interp.)",
    max_rel_err = max(abs(at(pk - aw) - 0.5) , abs(at(p2 + dw) - 0.5), 0))
  curve_err[[length(curve_err) + 1]] <- data.frame(grid = g, form = "double_normal",
    kind = "argmax on grid minus peak index (0 = peak is the maximum)",
    max_rel_err = abs(which.max(sel) - 15))
  # double Richards: package helper double_richards_natural() recovers the natural values
  nat <- c(x[10], 3 * bw, 1.7, 6 * bw, 3 * bw, 0.4); eng <- to_engine("double_richards", nat, x)
  h <- double_richards_natural(x, eng)
  want <- c(nat[1], nat[2], nat[3], nat[1] + nat[4], nat[5], nat[6])
  curve_err[[length(curve_err) + 1]] <- data.frame(grid = g, form = "double_richards",
    kind = "double_richards_natural() recovers the natural values",
    max_rel_err = max(abs(unname(h[1:6]) - want) / pmax(abs(want), 1)))
}
res <- do.call(rbind, c(rows, curve_err))
agg <- aggregate(max_rel_err ~ grid + form + kind, res, max)
print(agg, row.names = FALSE)
cat(sprintf("\nMaximum round-trip error over all grids and forms: %.3g\n",
            max(res$max_rel_err[res$kind == "round trip"])))
cat(sprintf("Largest curve-check deviation: %.3g (the 0.5 checks carry the raw-Gaussian offsets of the engine's start and end terms)\n",
            max(res$max_rel_err[res$kind != "round trip"])))

# ---- the data-derived defaults in natural units (CONFIG-SPEC 5.9) equal today's engine starts
bio <- biology(natural_mortality = 0.6,
               growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7), growth_cv = 0.1,
               maturity = c(length_50 = 75, length_95 = 100),
               length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- suppressMessages(opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio))
mids <- opal:::.opal_grid_mids(cfg)
cat("\nIO yellowfin length grid: ", min(mids), "-", max(mids), " by ", diff(mids)[1],
    " cm; mean ", mean(mids), ", SD ", round(sd(mids), 3), " cm\n", sep = "")
starts <- do.call(rbind, lapply(c("logistic", "double_normal", "double_richards"), function(f) {
  out <- opal:::.opal_selectivity_start(cfg, "selectivity_length", "fishing_ll_1", f)
  if (is.null(out)) return(NULL)
  nat <- to_natural(f, out$init, mids)
  data.frame(form = f, slot = nat_names[[f]], engine = round(out$init, 4), natural = signif(nat, 5))
}))
print(starts, row.names = FALSE)
# natural starts of the logistic read back: l50 at the half-mode length, l95 at the mode
ls <- starts[starts$form == "logistic", ]
cat("logistic fishing_ll_1: L95 = l50 + l95_minus_l50 = ",
    round(ls$natural[1] + ls$natural[2], 6), " cm (the pooled composition's mode)\n", sep = "")
# and the round trip of the start through natural units reproduces the engine start exactly
for (f in c("logistic", "double_normal", "double_richards")) {
  out <- opal:::.opal_selectivity_start(cfg, "selectivity_length", "fishing_ll_1", f)
  if (is.null(out)) next
  e2 <- to_engine(f, to_natural(f, out$init, mids), mids)
  cat(sprintf("start round trip, %s: max |engine - engine'| = %.3g\n", f, max(abs(e2 - out$init))))
}

# ---- numbers for the open questions
s <- sd(mids)
cat("\nQ2. Default prior SD 2 (engine units) for a location slot (l50, peak, ascending_l50) is\n",
    sprintf("  2 * sd(len_mid) = %.1f cm on the IO yellowfin grid (range %g-%g cm, mean %g).\n",
            2 * s, min(mids), max(mids), mean(mids)),
    sprintf("  Width slots: lognormal SD 2 on log(width) is a factor exp(2) = %.2f (95%% interval x/ %.0f).\n",
            exp(2), exp(2 * 1.96)),
    "  Double normal width slots: engine SD 2 on c = 2 log(width): SD 1 on log(width).\n", sep = "")
par4 <- io_yft_parameters$par_sel[4, ]   # fleet 4 (a double-normal fleet of the bundled 0.2.0 fit)
nat4 <- to_natural("double_normal", par4, mids)
names(nat4) <- nat_names$double_normal
gauss_sd <- nat4[3:4] / sqrt(2 * log(2))
cat("\nQ4. Bundled fit, fleet 4 (", io_yft_reference$fleet_names[4], "), double normal: peak ",
    round(nat4[1], 1), " cm, plateau_fraction ", round(nat4[2], 3), ", peak2 ",
    round(dn_peak2(nat4, mids), 1), " cm\n", sep = "")
cat(sprintf("  ascending: half-width at 0.5 = %.1f cm, Gaussian SD = %.1f cm; descending: %.1f cm vs SD %.1f cm (ratio %.4f)\n",
            nat4[3], gauss_sd[1], nat4[4], gauss_sd[2], sqrt(2 * log(2))))
cat(sprintf("  default prior at the start, SD 1 on log(width): ascending interval (x/ e) %.1f - %.1f cm\n",
            nat4[3] / exp(1), nat4[3] * exp(1)))

# ---- engine values that do not invert (spec: representable range |p| <= 15 on logit rows, p >= -700 on log rows)
cat("\nLogit slot round trip logit(expit(p)) - p, stable forms:\n")
for (p in c(-15, -7, -4, 0, 4, 7, 15, 20)) cat(sprintf("  p = %4g: error %.2g\n", p, abs(logit(expit(p)) - p)))
clamp_logit <- function(p) pmin(pmax(p, -700), 15)   # asymmetric: near 0 is exact, near 1 loses digits
clamp_log <- function(p) pmin(pmax(p, -700), 700)
sentinel <- -999
cat(sprintf("Sentinel slot %g: logit row -> expit(clamp) = %.3g; log row -> exp(clamp) = %.3g (exp(sentinel) = %.3g); exact engine value kept in the legacy record\n",
            sentinel, expit(clamp_logit(sentinel)), exp(clamp_log(sentinel)), exp(sentinel)))
cat(sprintf("Sentinel -100 on a log row: exp(-100) = %.3g (representable, no clamp)\n", exp(-100)))
# init, bounds and prior centre are clamped together: the centre of the 0.2.0 sentinel prior stays valid
# and the prior term of a fixed sentinel slot is the same constant (normal(centre, 2) at the value)
engine_prior <- function(v, centre) dnorm(v, centre, 2, log = TRUE)
cat(sprintf("Sentinel prior term: engine value %g centre %g: %.4f; clamped value %g centre %g: %.4f\n",
            sentinel, sentinel, engine_prior(sentinel, sentinel), clamp_logit(sentinel), clamp_logit(sentinel),
            engine_prior(clamp_logit(sentinel), clamp_logit(sentinel))))
cat("  (clamping only init would give the centre expit(-999) = 0 on the probability scale: setup_prior rejects it)\n")
cat(sprintf("Bundled fit, DN fleet end slot at the bound 7: expit then logit error %.2g\n", abs(logit(expit(7)) - 7)))
x <- io_len; bw <- 5; lim <- 0.99 * max(x) - bw
eng <- c((198 - mean(x)) / sd(x), 0, 0, 0, -9, -9)
cat(sprintf("DN peak 198 cm (limit %.1f cm): finite curve = %s, max %.5f\n", lim,
            all(is.finite(sel_double_normal(x, eng))), max(sel_double_normal(x, eng))))

# ---- plausibility guard (spec: setup_selectivity_implausible_width), IO yellowfin fishing_ll_1 grid
guard <- function(form, nat, x) {
  xmax <- max(x); span <- diff(range(x))
  switch(form,
    logistic = nat[1] + nat[2] > xmax,
    double_normal = nat[3] > span || nat[4] > span,
    double_richards = nat[1] + nat[2] > xmax || nat[5] > span)
}
ok  <- c(52.85, 79.65, 0, 0, 0, 0)          # the data-derived start: L95 = 132.5 cm
bad <- c(52.85, 200, 0, 0, 0, 0)            # L95 = 252.85 cm > 202.5
cat(sprintf("\nGuard, logistic start (L95 %.1f cm, largest grid value %.1f): fires = %s\n", sum(ok[1:2]), max(io_len), guard("logistic", ok, io_len)))
cat(sprintf("Guard, logistic l95_minus_l50 = 200 cm (L95 %.2f cm): fires = %s\n", sum(bad[1:2]), guard("logistic", bad, io_len)))
dn_ok  <- c(132.5, 0.018, 79.65, 10.24, 1.2e-4, 1.2e-4)
dn_bad <- c(132.5, 0.018, 250, 10.24, 1.2e-4, 1.2e-4)
cat(sprintf("Guard, double normal start widths (span %.0f cm): fires = %s; ascending_width 250 cm: fires = %s\n",
            diff(range(io_len)), guard("double_normal", dn_ok, io_len), guard("double_normal", dn_bad, io_len)))

# ---- Gemini review items (B3, B4, S2, N2)
# N2: the curve at peak - ascending_width for the data-derived start of fishing_ll_1 (double normal)
x <- io_len
nat <- c(132.5, expit(-4), 79.65, 10.24, expit(-9), expit(-9))
sel <- sel_double_normal(x, to_engine("double_normal", nat, x))
at <- function(v) approx(x, sel, xout = v)$y
cat(sprintf("\nN2. Double normal start of fishing_ll_1: curve at peak - ascending_width (%.2f cm) = %.3f (the raw Gaussian is 0.5; the grid ends at %.1f cm and the limb has not fallen to 0 by then)\n",
            nat[1] - nat[3], at(nat[1] - nat[3]), min(x)))

# B3: infinite bounds map to infinite bounds; the clamp touches finite values only
bound_to_natural <- function(p, row) {       # engine bound -> natural bound, row = "none"/"log"/"logit"
  if (is.infinite(p)) return(switch(row, none = p, log = if (p < 0) 0 else Inf, logit = if (p < 0) 0 else 1))
  p
}
cat("B3. engine bounds -Inf/Inf: none rows ", bound_to_natural(-Inf, "none"), "/", bound_to_natural(Inf, "none"),
    "; log rows ", bound_to_natural(-Inf, "log"), "/", bound_to_natural(Inf, "log"),
    "; logit rows ", bound_to_natural(-Inf, "logit"), "/", bound_to_natural(Inf, "logit"),
    " (natural 0 and 1 are allowed as logit bounds, init and prior_par1 stay in (0, 1))\n", sep = "")

# B4: round-off at the default bounds, detection with a tolerance, init clamped into the engine bounds
b <- 7; nat_b <- expit(b); back <- logit(nat_b)
cat(sprintf("B4. default engine bound 7 -> natural %.17g -> engine %.17g (error %.2g); detected as the default bound with tolerance 1e-12: %s\n",
            nat_b, back, back - b, abs(back - b) < 1e-12))
cat(sprintf("    an init written at the natural upper bound converts to %.17g, outside the engine bound %g by %.2g; clamped into the bounds: %.17g\n",
            back, b, back - b, min(max(back, -b), b)))

# S2: singularities of the double normal and the upper clamp of log rows
singular <- function(x, peak_nat, aw, dw, pf) {
  nat <- c(peak_nat, pf, aw, dw, 1e-4, 1e-4)
  all(is.finite(sel_double_normal(x, to_engine("double_normal", nat, x))))
}
mm <- io_len * 10
for (g in list(list("io_yft (cm)", io_len), list("mm grid", mm))) {
  x <- g[[2]]; s <- sd(x); aw <- 0.1 * diff(range(x))
  cat(sprintf("S2. %s: peak at xmin finite = %s; peak xmin + 1e-9 s finite = %s; peak xmin + 1e-4 aw finite = %s; interior peak finite = %s\n",
              g[[1]], singular(x, min(x), aw, aw, 0.1), singular(x, min(x) + 1e-9 * s, aw, aw, 0.1),
              singular(x, min(x) + 1e-4 * aw, aw, aw, 0.1), singular(x, mean(x), aw, aw, 0.1)))
  ok <- sapply(c(5, 7, 15, 30, 36, 37, 38, 40), function(p)
    all(is.finite(sel_double_normal(x, c(0, 0, p, p, -9, -9)))))
  cat("    double normal widths slot p = 5, 7, 15, 30, 36, 37, 38, 40 finite:", ok, "\n")
  rich <- all(is.finite(sel_double_richards(x, rep(30, 6)))); lg <- all(is.finite(sel_logistic(x, c(0, 30, 0, 0, 0, 0))))
  cat(sprintf("    double Richards all slots at 30 finite = %s; logistic width slot 30 finite = %s\n", rich, lg))
}
cat("    upper clamp for log rows: 30 (engine finite to 37 for the double normal on both grids; 30 is a width of ",
    sprintf("%.2g", sqrt(log(2) * exp(30))), " grid SDs)\n", sep = "")
# the rule that keeps peak off the singular edge: (peak - xmin) / (ascending_width / sqrt(log 2)) >= 1e-7
