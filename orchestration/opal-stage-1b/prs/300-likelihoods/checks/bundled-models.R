# Composition records of the bundled models (legacy preset, as in #299's tests): sample sizes,
# cells, repeated selectivity parameters, and the total n that each rule of Q2 would simulate.
opal <- Sys.getenv("OPAL_299", "/home/user/opal-299r")
suppressMessages(devtools::load_all(opal, quiet = TRUE, helpers = FALSE))
setwd(file.path(opal, "tests/testthat"))
for (f in list.files(".", "^helper.*R$")) source(f)
for (model in c("opakapaka", "io_yft", "opal_baseline", "wcpo_bet")) {
  e <- walk_both(walk_config(model))$e
  for (r in split(e$composition_records, e$composition_records$component)) {
    n <- r$n
    small <- n < 0.5
    part <- n - floor(n)
    cat(sprintf("%s, %s (%s): %d samples, median n %.2f, %d cells, %d of them used\n", model,
                r$component[1], r$distribution[1], length(n), median(n),
                sum(r$obs_end - r$obs_start + 1), sum(lengths(r$cells))))
    cat(sprintf("  n below 0.5: %d samples with %.1f of %.1f\n", sum(small), sum(n[small]), sum(n)))
    cat(sprintf("  n below 1 (no residual): %d samples with %.1f (%.1f%% of n); n from 1 to 5: %d samples; near 1 by rounding: %d\n",
                sum(n < 1), sum(n[n < 1]), 100 * sum(n[n < 1]) / sum(n), sum(n >= 1 & n < 5),
                sum(abs(n - 1) < 1e-9)))
    cat(sprintf(paste0("  mean simulated total: A nearest %d, B %.0f, C %d, D %.0f",
                       " (SD between simulations %.1f); samples without fish: A %d, D %.0f\n"),
                sum(floor(n + 0.5)), sum(floor(n + 0.5)) + sum(n[small]),
                sum(floor(n + 0.5)) + sum(small), sum(floor(n) + part),
                sqrt(sum(part * (1 - part))), sum(small), sum((1 - part)[n < 1])))
  }
  repeats <- function(x) sum(duplicated(x[!is.na(x)]))
  cat("  par_sel elements that repeat another:", repeats(e$map$par_sel), "\n")
}
