# Equality checks: F and D give identical objective and gradient (1e-12
# relative) on every configuration; F/D with one partition equal A; S0, S1
# and S2 agree. Checked at the starting values and at a perturbed point.
# Usage: Rscript --no-init-file equality.R   (writes equality.csv)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine.R"))

configs <- list(c("shark", 1), c("shark", 2), c("tuna", 1), c("tuna", 2),
                c("tuna", 4), c("tuna", 8))
rel <- function(a, b) max(abs(a - b)) / max(abs(b), 1e-300)
rows <- list()
for (cc in configs) {
  cfg <- make_config(cc[1], as.integer(cc[2]))
  dat <- make_data(cfg)
  par <- make_par(cfg)
  set.seed(99)
  forms <- list(c("F", "S0"), c("D", "S0"), c("F", "S1"), c("F", "S2"))
  if (cfg$P == 1) forms <- c(forms, list(c("A", "S0"), c("A", "S1"), c("A", "S2")))
  objs <- lapply(forms, function(fv) make_obj(cfg, dat, fv[1], fv[2], par))
  x0 <- objs[[1]]$par
  x1 <- x0 + rnorm(length(x0), 0, 0.02)
  for (pt in list(list("start", x0), list("perturbed", x1))) {
    ref_f <- objs[[1]]$fn(pt[[2]]); ref_g <- objs[[1]]$gr(pt[[2]])
    for (i in seq_along(forms)[-1]) {
      fv <- objs[[i]]$fn(pt[[2]]); gv <- objs[[i]]$gr(pt[[2]])
      rows[[length(rows) + 1]] <- data.frame(
        config = cc[1], P = cfg$P, point = pt[[1]], reference = "F-S0",
        compared = paste(forms[[i]], collapse = "-"), objective = ref_f,
        rel_diff_fn = rel(fv, ref_f), rel_diff_gr = rel(gv, ref_g),
        n_par = length(x0), finite = is.finite(fv) && all(is.finite(gv)))
    }
  }
  # Numeric (non-AD) run of the engine agrees with the tape
  num <- run_engine(objs[[1]]$env$parList(x1), dat, cfg, "F", "S0")
  rows[[length(rows) + 1]] <- data.frame(config = cc[1], P = cfg$P, point = "perturbed",
    reference = "F-S0", compared = "F-S0 plain R", objective = objs[[1]]$fn(x1),
    rel_diff_fn = rel(num, objs[[1]]$fn(x1)), rel_diff_gr = NA, n_par = length(x0),
    finite = is.finite(num))
  cat(cc, "done\n")
}
res <- do.call(rbind, rows)
res$pass <- res$rel_diff_fn < 1e-12 & (is.na(res$rel_diff_gr) | res$rel_diff_gr < 1e-12)
write.csv(res, file.path(here, "equality.csv"), row.names = FALSE)
print(res[, c("config", "P", "point", "compared", "rel_diff_fn", "rel_diff_gr", "pass")])
cat("ALL PASS:", all(res$pass), "\n")
