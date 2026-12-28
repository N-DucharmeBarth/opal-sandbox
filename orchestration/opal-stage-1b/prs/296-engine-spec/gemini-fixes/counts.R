# Gemini B3: how many samples of the bundled models change under one rule for
# simulated data and residuals. Usage: OPAL=<opal checkout> Rscript --no-init-file counts.R
suppressMessages(pkgload::load_all(Sys.getenv("OPAL"), quiet = TRUE))
e <- new.env(); for (x in list.files(file.path(Sys.getenv("OPAL"), "data"), full.names = TRUE)) load(x, e)
half_up <- function(n) as.integer(floor(n + 0.5))
one <- function(name, d, type) {
  g <- function(s) d[[paste0(type, "_", s)]]
  n <- unlist(g("n_fi")); if (is.null(n)) n <- unlist(split(g("n"), g("fishery")))
  nb <- g("nbins_i"); if (!length(nb)) nb <- rep(g("maxbin") - g("minbin") + 1L, 1)[g("fishery_f")][rep(seq_along(g("n_f")), g("n_f"))]
  x <- split(g("obs_flat"), rep(seq_along(nb), nb)); stopifnot(length(x) == length(n), sum(nb) == length(g("obs_flat")))
  now <- lapply(x, half_up); rule <- Map(function(a, m) .opal_integerize_composition(a, m)$counts, x, n)
  drawn <- vapply(x, function(a) as.integer(sum(a)), 1L); m <- half_up(n)
  cat(sprintf("%-14s %s %5d samples | residuals: counts differ in %d (%.0f%%), total differs in %d, largest change of a total %d of %d | simulation: n differs in %d (%.0f%%), by at most %d; n rounds to 0 in %d\n",
    name, type, length(n), sum(!mapply(identical, now, rule)), 100 * mean(!mapply(identical, now, rule)),
    sum(vapply(now, sum, 1L) != m), max(abs(vapply(now, sum, 1L) - m)), m[which.max(abs(vapply(now, sum, 1L) - m))],
    sum(drawn != m), 100 * mean(drawn != m), max(abs(drawn - m)), sum(m == 0)))
}
q <- opaka_quickstart_inputs()
one("opakapaka", q$data, "lf"); one("io_yft", e$io_yft_data, "lf")
for (t in c("lf", "wf")) one("opal_baseline", e$opal_baseline_data, t)
o <- RTMB::MakeADFun(function(p) opal_model(p, q$data), q$parameters, map = q$map, silent = TRUE)
set.seed(1); s <- o$simulate()$lf_obs_flat; i <- seq_len(q$data$lf_nbins_i[1])
cat(sprintf("opal today, Opakapaka: sample 1 has n = %.5f and simulate() draws %d fish\n", unlist(q$data$lf_n_fi)[1], as.integer(sum(s[i]))))
