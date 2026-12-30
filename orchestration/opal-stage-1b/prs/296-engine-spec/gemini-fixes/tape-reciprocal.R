# Tape cost of the reciprocal cap (ENGINE-SPEC R26, R28).
# Needs opal b69f483b + engine-prototype.patch + ../cap-form/cap-form.patch + tape-reciprocal.patch.
# Usage: OPAL_PROTO=<that checkout> Rscript --no-init-file tape-reciprocal.R
Sys.setenv(OMP_NUM_THREADS = 1, OPENBLAS_NUM_THREADS = 1)
dir <- Sys.getenv("OPAL_PROTO")
suppressMessages(pkgload::load_all(dir, quiet = TRUE))
e <- new.env()
for (x in list.files(file.path(dir, "data"), full.names = TRUE)) load(x, e)
q <- opaka_quickstart_inputs()
models <- list(opakapaka = list(data = q$data, parameters = q$parameters, map = q$map),
  io_yft = list(data = e$io_yft_data, parameters = e$io_yft_parameters, map = e$io_yft_map),
  opal_baseline = list(data = e$opal_baseline_data, parameters = e$opal_baseline_parameters, map = e$opal_baseline_map))
tape_lines <- function(o) { f <- tempfile(); sink(f); RTMB::GetTape(o)$print(); sink(); length(readLines(f)) - 1L }
build <- function(m, catch, cap, step) {
  if (step) {
    d <- m$data; y <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
    for (f in seq_len(d$n_fishery)) for (a in seq_len(d$n_age)) mult[f, , a] <- 1 + 0.2 * sin(2 * pi * y / 40 + f) * (a / d$n_age)
    m$data$sel_mult_fya <- mult
  }
  o <- options(opal.proto.purpose = "estimation", opal.proto.fixed = TRUE, opal.proto.sel = "batched",
               opal.proto.zero_cells = TRUE, opal.proto.lik = "lean", opal.proto.dyn = "ops",
               opal.proto.catch = catch, opal.proto.cap_form = cap)
  on.exit(options(o))
  d <- opal_proto_stamp_data(m$data, m$map, m$parameters)
  RTMB::MakeADFun(cmb(opal_model, d), m$parameters, map = m$map, silent = TRUE)
}
tab <- NULL
for (nm in names(models)) for (step in c(FALSE, TRUE)) {
  o <- list(none = build(models[[nm]], "pope", NULL, step), first = build(models[[nm]], "pope_cap_scalar_age", NULL, step),
            reciprocal = build(models[[nm]], "pope_cap_scalar_age", "reciprocal", step))
  n <- vapply(o, tape_lines, 1L); f <- vapply(o, function(x) x$fn(x$par), 1); g <- lapply(o, function(x) x$gr(x$par))
  tab <- rbind(tab, data.frame(model = nm, per_step_sel = step, tape_none = n[1], first_pct = 100 * (n[2] / n[1] - 1),
    reciprocal_pct = 100 * (n[3] / n[1] - 1), fn_diff = f[3] - f[1], gr_rel = max(abs(g[[3]] - g[[1]])) / max(abs(g[[1]]))))
  print(tab[nrow(tab), ], row.names = FALSE, digits = 4); rm(o); invisible(gc())
}
