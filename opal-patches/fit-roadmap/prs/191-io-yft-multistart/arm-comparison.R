D <- "/tmp/claude-0/s/465815167109/scratchpad/run-b"
m <- readRDS(file.path(D, "inst/extdata/io_yft_multistart.rds"))
old <- "/home/user/opal/inst/extdata"
stored_old <- readRDS(file.path(old, "io_yft_age_sf_fit.rds"))$object
stored_new <- readRDS(file.path(D, "inst/extdata/io_yft_age_sf_fit.rds"))$object
cat(sprintf("stored AGE-SF: old %.10f new %.10f diff %.2e, max|dpar| %.2e\n",
  stored_old$fit$opt$objective, stored_new$fit$opt$objective,
  stored_new$fit$opt$objective - stored_old$fit$opt$objective,
  max(abs(stored_new$fit$opt$par - stored_old$fit$opt$par))))
cat("hours:\n"); print(m$hours)
cat("arm_b fit/refit hours:", m$arm_b$fit_hours, m$arm_b$refit_hours, "\n")
sel_row <- function(r) { if (is.null(r$settings$selected)) r$settings$selected <- r$table$start[1]; r$table[r$table$start == r$settings$selected, ] }
sel_par <- function(r) { k <- paste0("minimum_", sel_row(r)$minimum); if (!k %in% names(r$optima)) k <- if (is.null(r$settings$selected)) 1L else r$settings$selected; r$optima[[k]]$par }
rows <- list()
for (nm in names(m$models)) {
  a <- m$models[[nm]]; b <- m$arm_b$models[[nm]]
  best <- min(c(a$table$objective, b$table$objective), na.rm = TRUE)
  for (arm in c("a", "b")) {
    r <- if (arm == "a") a else b
    s <- sel_row(r); p <- sel_par(r)
    rows[[length(rows) + 1]] <- data.frame(model = nm, arm = arm, n_starts = nrow(r$table),
      n_minima = nrow(r$minima), selected = s$start, objective = sprintf("%.6f", s$objective),
      delta_best = signif(s$objective - best, 3), conv = s$convergence,
      max_grad = signif(s$max_gradient, 2), check = s$check_passed,
      log_B0 = round(p[["log_B0"]], 4), B0_Mt = round(s$B0 / 1e6, 3),
      dep = round(s$terminal_depletion, 4), cpu = r$machine$cpu)
  }
  pa <- sel_par(a); pb <- sel_par(b)
  d <- abs(pa - pb); 
  cat(sprintf("%s: selected-optimum max |par a - par b| = %.2e\n", nm, max(d)))
}
tab <- do.call(rbind, rows); print(tab, row.names = FALSE)
cat("\nAll minima per model and arm:\n")
for (nm in names(m$models)) for (arm in c("a","b")) {
  r <- if (arm == "a") m$models[[nm]] else m$arm_b$models[[nm]]
  cat(nm, arm, ":", paste(sprintf("%.4f (n=%d, B0 %.3f, dep %.3f, from %s)", r$minima$objective, r$minima$n_starts, r$minima$B0/1e6, r$minima$terminal_depletion, r$minima$start), collapse = "; "), "\n")
}
# AGE's two minima: which selectivity parameters differ
age <- m$models$AGE
if (length(age$optima) > 1) {
  p1 <- age$optima[[1]]$par; p2 <- age$optima[[2]]$par
  d <- p2 - p1; o <- order(-abs(d))[1:12]
  cat("\nAGE minimum 2 - minimum 1, largest differences:\n")
  print(data.frame(i = o, name = names(p1)[o], m1 = round(p1[o], 3), m2 = round(p2[o], 3), diff = round(d[o], 3)))
  sel <- names(p1) == "par_sel"; cat("par_sel elements differing by > 0.1:", sum(abs(d[sel]) > 0.1), "of", sum(sel), "\n")
  print(m$models$AGE$minima[, grep("^nll_", names(m$models$AGE$minima))])
}
np <- m$models$`AGE-SF-NP`
cat("\nAGE-SF-NP table:\n"); print(np$table[, c("start","objective","convergence","max_gradient","positive_hessian","minimum","B0","terminal_depletion")])
cat("\nbridge new (a):\n"); print(readRDS(file.path(D, "inst/extdata/io_yft_bridge.rds"))[, -2])
cat("\nbridge arm b:\n"); print(m$arm_b$bridge[, -2])
cat("\nbridge committed:\n"); print(readRDS(file.path(old, "io_yft_bridge.rds"))[, -2])
