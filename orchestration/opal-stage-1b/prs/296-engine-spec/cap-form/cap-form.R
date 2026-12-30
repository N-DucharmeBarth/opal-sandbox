# Two forms of the scalar harvest-rate cap (#351), ENGINE-SPEC R26-R28.
#   pope_cap_scalar      hbar = sum_f F_f max_a sel_fa      (the study's bound)
#   pope_cap_scalar_age  hmax = max_a sum_f F_f sel_fa      (cap-form.patch)
# Needs opal b69f483b + engine-prototype.patch + cap-form.patch.
# Usage: OPAL_PROTO=<that checkout> Rscript --no-init-file cap-form.R
Sys.setenv(OMP_NUM_THREADS = 1, OPENBLAS_NUM_THREADS = 1)
suppressMessages(pkgload::load_all(Sys.getenv("OPAL_PROTO"), quiet = TRUE))
e <- new.env()
for (x in list.files(file.path(Sys.getenv("OPAL_PROTO"), "data"), full.names = TRUE)) load(x, e)
q <- opaka_quickstart_inputs()
models <- list(
  opakapaka = list(data = q$data, parameters = q$parameters, map = q$map),
  io_yft = list(data = e$io_yft_data, parameters = e$io_yft_parameters, map = e$io_yft_map),
  opal_baseline = list(data = e$opal_baseline_data, parameters = e$opal_baseline_parameters,
                       map = e$opal_baseline_map))
forms <- c(none = "pope", bound = "pope_cap_scalar", age = "pope_cap_scalar_age")
tape_lines <- function(o) { f <- tempfile(); sink(f); RTMB::GetTape(o)$print(); sink(); length(readLines(f)) - 1L }
build <- function(m, form, step = FALSE, lean = TRUE) {
  if (step) {
    d <- m$data; y <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
    for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age))
      mult[f, , a] <- 1 + 0.2 * sin(2 * pi * y / 40 + f) * (a / d$n_age)
    m$data$sel_mult_fya <- mult
  }
  o <- options(opal.proto.purpose = "estimation", opal.proto.fixed = TRUE, opal.proto.sel = "batched",
               opal.proto.zero_cells = TRUE, opal.proto.lik = if (lean) "lean" else "plain",
               opal.proto.dyn = "ops", opal.proto.catch = form)
  on.exit(options(o))
  d <- opal_proto_stamp_data(m$data, m$map, m$parameters)
  RTMB::MakeADFun(cmb(opal_model, d), m$parameters, map = m$map, silent = TRUE)
}
cat("a, d) tape lines and exactness at the start values (recommended lean combination)\n")
tab <- list()
for (nm in names(models)) for (step in c(FALSE, TRUE)) {
  o <- lapply(forms, function(f) build(models[[nm]], f, step))
  n <- vapply(o, tape_lines, 1L); f <- vapply(o, function(x) x$fn(x$par), 1); g <- lapply(o, function(x) x$gr(x$par))
  tab[[length(tab) + 1L]] <- data.frame(model = nm, per_step_sel = step, tape_none = n[1], bound_pct = 100 * (n[2] / n[1] - 1),
    age_pct = 100 * (n[3] / n[1] - 1), fn_diff_bound = f[2] - f[1], fn_diff_age = f[3] - f[1],
    gr_rel_bound = max(abs(g[[2]] - g[[1]])) / max(abs(g[[1]])), gr_rel_age = max(abs(g[[3]] - g[[1]])) / max(abs(g[[1]])))
  print(tab[[length(tab)]], row.names = FALSE, digits = 4); rm(o); invisible(gc())
}
tab <- do.call(rbind, tab); write.csv(tab, "tape.csv", row.names = FALSE)

# The factor recomputed from a report (plain R).
factors <- function(rep, d) {
  out <- NULL
  for (y in seq_len(d$n_year)) for (s in seq_len(d$n_season)) {
    c_f <- d$catch_obs_ysf[y, s, ]; if (!any(c_f > 0)) next
    S <- matrix(rep$sel_fya[, y, ], d$n_fishery); W <- matrix(rep$weight_fya_mod[, y, ], d$n_fishery); W[d$catch_units_f != 1, ] <- 1
    N <- rep$number_ysa[y, s, ]; F <- c_f / (as.numeric((S * W) %*% N) + 1e-6)
    k <- function(h) 1 - 0.001 * RTMB::logspace_add(log(2) - (1 - h) / 0.001, 0) / (h + 1e-12)
    hb <- sum(F * apply(S, 1, max)); hm <- max(colSums(F * S))
    out <- rbind(out, c(y = y, sumF = sum(F), hbar = hb, hmax = hm, k_bound = k(hb), k_age = k(hm)))
  }
  as.data.frame(out)
}
cat("\nb) fleets on different ages. Toy: 2 fleets, 2 age classes each, 100 fish per class, 120 caught by each\n")
S <- rbind(c(1, 1, 0, 0), c(0, 0, 1, 1)); F <- c(120, 120) / 200
k <- function(h) 1 - 0.001 * RTMB::logspace_add(log(2) - (1 - h) / 0.001, 0) / (h + 1e-12)
print(c(hbar = sum(F), hmax = max(colSums(F * S)), k_bound = k(sum(F)), k_age = k(max(colSums(F * S)))))
cat("Opakapaka modified: fleet 1 takes the first half of the ages, fleet 2 the rest (0/1 selectivity); each takes 55% of its fish in one step\n")
m <- models$opakapaka; d <- m$data; h <- floor(d$n_age / 2)
sel <- matrix(0, d$n_fishery, d$n_age); sel[1, 1:h] <- 1; sel[-1, (h + 1):d$n_age] <- 1
d$sel_fa_external <- sel; d$catch_obs_ysf <- 0.05 * d$catch_obs_ysf; m$data <- d   # other steps far from the limit
rb <- build(m, "pope", lean = FALSE)$report()
yy <- 30L; W <- rb$weight_fya_mod[1, yy, ]; N <- rb$number_ysa[yy, 1, ]
co <- d$catch_obs_ysf; co[yy, 1, ] <- 0
for (f in 1:2) co[yy, 1, f] <- 0.55 * sum(N * sel[f, ] * (if (d$catch_units_f[f] == 1) W else 1))
m$data$catch_obs_ysf <- co
res <- lapply(forms, function(f) build(m, f, lean = FALSE)$report())
print(subset(factors(res$none, m$data), y == yy), row.names = FALSE)
got <- sapply(res, function(r) { x <- r$catch_pred_ysf[yy, 1, 1:2] / co[yy, 1, 1:2]; c(taken = x, min_N = min(r$number_ysa[yy + 1, 1, ])) })
print(got, digits = 6)
# The gradient where the cap binds (each fleet asked for 100.2% and 99.9% of its fish), against central differences
for (f in 1:2) m$data$catch_obs_ysf[yy, 1, f] <- co[yy, 1, f] / 0.55 * c(1.002, 0.999)[f]
for (fm in forms[-1]) { o <- build(m, fm); g <- as.numeric(o$gr(o$par)); set.seed(1); v <- rnorm(length(g)); v <- v / sqrt(sum(v^2)); e1 <- 1e-6
  cat(fm, "gradient along a random direction", sum(g * v), "central difference", (o$fn(o$par + e1 * v) - o$fn(o$par - e1 * v)) / (2 * e1), "\n") }

cat("\nc) lowered log B0\n")
inf <- list()
for (nm in names(models)) for (dl in c(-1.5, -3)) for (fm in names(forms)) {
  o <- build(models[[nm]], forms[[fm]]); p <- o$par; i <- names(p) == "log_B0"; p[i] <- p[i] + dl
  fn <- o$fn(p); g <- o$gr(p); r <- tryCatch(o$report(o$env$last.par), error = function(e) NULL)
  H <- r$hrate_ysa; N <- r$number_ysa
  inf[[length(inf) + 1L]] <- data.frame(model = nm, d_logB0 = dl, form = fm, fn = fn, gr_finite = all(is.finite(g)),
    max_abs_gr = max(abs(g)), max_rate = max(H), min_N = min(N[seq_len(dim(N)[1] - 1), , ], N[dim(N)[1], 1, ]))
}
inf <- do.call(rbind, inf); print(inf, row.names = FALSE, digits = 5); write.csv(inf, "infeasible.csv", row.names = FALSE)
