# Reruns every check and stores its output as <name>.txt beside it. From this folder:
#   Rscript --no-init-file run.R
# Needs R 4.6.2 with RTMB 2.0, RTMBdist 1.2.1, TMB 1.9.25 (/opt/renv46). bundled-models.R
# also needs opal at 299-engine-core (6985d453): OPAL_299, default /home/user/opal-299r.
checks <- c(
  "residuals-counts",   # residual ranges of whole-count samples against integration
  "residuals-index",    # index residuals by method against the exact normal answer
  "residuals-trap",     # a data.term.indicator given to oneStepPredict() gives wrong values
  "densities",          # Dirichlet-multinomial against ddirmult(), sums to 1, small p, large n
  "simulation-mixed",   # samples of several kinds in one vector, with random deviations
  "simulation-size",    # n rounded at random inside the simulation branch (Q2, option D)
  "worked-numbers",     # the examples of Q1 and Q3
  "bundled-models")     # n, cells and simulated totals of the bundled models
for (name in checks) {
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
    c("--no-init-file", paste0(name, ".R")), stdout = TRUE, stderr = FALSE))
  writeLines(out, paste0(name, ".txt"))
  status <- attr(out, "status")
  cat(name, if (is.null(status)) "done" else "FAILED", "\n")
}
