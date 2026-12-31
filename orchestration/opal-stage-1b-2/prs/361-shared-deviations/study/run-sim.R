# Simulation (#361). Rscript run-sim.R <model> <from> <to> <worker> <workers> <case,case,...>
# One file per case and replicate block in $OUT; a finished replicate is not run again.
source("lib.R"); a <- commandArgs(TRUE); reps <- as.integer(a[2]):as.integer(a[3]); wk <- as.integer(a[4]); nw <- as.integer(a[5])
out <- Sys.getenv("OUT", "/tmp/out361"); dir.create(out, FALSE, TRUE); sigma <- 0.6
# truth: "model" = the distribution that the density implies; "sigma" = SD sigma_r, shared as in the
# fit; "indep" = SD sigma_r, one value per step. Methods: F the formula; S = 1 - SE^2/sigma^2;
# V = the implied prior variance in full; B1 = 1; LV, L1 = Laplace with b = V, 1.
case <- function(map, copies = "once", lambda = 1, info = 1, truth = "model", methods) as.list(environment())
cases <- list(
  id = case("id", methods = c("F", "B1", "L1")), id_t = case("id", info = .1, methods = c("F", "B1", "L1")),
  tied = case("tied", methods = c("F", "V")), tied_t = case("tied", info = .1, methods = c("F", "V")),
  tied_ind = case("tied", truth = "indep", methods = c("F", "V")), tied_ind_t = case("tied", info = .1, truth = "indep", methods = c("F", "V")),
  pairs = case("pairs", methods = c("F", "V", "LV")), pairs_t = case("pairs", info = .1, methods = c("F", "V", "LV")),
  leg = case("pairs", "steps", methods = c("F", "S", "V", "LV")), leg_t = case("pairs", "steps", info = .1, methods = c("F", "S", "V", "LV")),
  leg_sig = case("pairs", "steps", truth = "sigma", methods = c("F", "S")), leg_sig_t = case("pairs", "steps", info = .1, truth = "sigma", methods = c("F", "S")),
  year = case("year", methods = c("F", "V")), year_leg = case("year", "steps", methods = c("F", "S")), year_ind = case("year", truth = "indep", methods = "F"))
for (l in c(.25, .5, 2, 4)) for (tr in c("model", "sigma")) cases[[paste0("lam", l, "_", tr)]] <- case("id", lambda = l, truth = tr, methods = c("F", "S", "B1", "V", "LV", "L1"))
run <- strsplit(a[6], ",")[[1]]; m0 <- load_model(a[1])
maps <- function(m, k) list(col = switch(k, id = 1:m$n, tied = tie_end(m$n, 3), pairs = per_year(m$n, 2), year = per_year(m$n, 4)),
                            coli = switch(k, id = 1:m$ni, tied = tie_end(m$ni, 3), pairs = per_year(m$ni, 2), year = 1:m$ni))
one <- function(cn, cs, m, sim, r) {
  d <- c(maps(m, cs$map), copies = cs$copies); set.seed(361000 + r); bad <- 0
  o0 <- NULL; w <- if (cs$copies == "steps") c(tabulate(d$col)[d$col], tabulate(d$coli)[d$coli]) else rep(1, m$n + m$ni)
  v <- if (cs$truth == "model") sigma^2 / (w * cs$lambda) else rep(sigma^2, m$n + m$ni); k <- seq_len(m$n)
  repeat { u <- rnorm(m$n); ui <- rnorm(m$ni); if (cs$truth != "indep") { u <- u[match(d$col, d$col)]; ui <- ui[match(d$coli, d$coli)] }
    dat <- simulate_data(m, sim, u * sqrt(v[k]), ui * sqrt(v[-k]), sigma, v[k] / 2, v[-k] / 2); if (dat$r$pen < 1e-8 || bad > 200) break; bad <- bad + 1 }
  o <- make_tape(m, d, dat$index_obs, dat$comp_obs, sigma = sigma); ti <- tape_info(m, o); V <- o$V0 / cs$lambda
  tq <- quant(sim, dat$x); res <- list(data.frame(method = "truth", ok = TRUE, settled = TRUE, refits = 0, t(tq)))
  x <- o$par; x[ti$z] <- 0; f0 <- fit_pen(o, ti, x, 1, 1, cs$lambda)
  fv <- function(b) fit_pen(o, ti, keep_recruits(o, ti, f0$par, b[k], b[-k], sigma), b[k], b[-k], cs$lambda)
  laplace <- as.integer(Sys.getenv("LAPLACE", "60")) # replicates with a Laplace fit
  for (me in cs$methods[r <= laplace | !cs$methods %in% c("L1", "LV")]) { sec <- system.time(q <- tryCatch({
    f <- switch(me, F = fit_iterate(o, ti, f0$par, cs$lambda, sigma), S = fit_iterate(o, ti, f0$par, cs$lambda, sigma, v0 = 1),
      B1 = f0, V = fv(V), LV = , L1 = { b <- if (me == "LV") V else rep(1, m$n + m$ni); s <- fv(b)
        fit_laplace(m, d, dat, b[k], b[-k], cs$lambda, sigma, s) })
    data.frame(method = me, ok = f$ok, settled = f$settled %||% TRUE, refits = f$refits %||% 1, t(quant(f[["o"]] %||% o, f$par))) },
    error = function(e) { message(cn, " ", r, " ", me, ": ", conditionMessage(e)); NULL }))[[3]]; if (!is.null(q)) res <- c(res, list(q)) }
  cbind(case = cn, rep = r, infeasible = bad, do.call(rbind, res))
}
for (cn in run) { cs <- cases[[cn]]; m <- scale_info(m0, cs$info); sim <- make_tape(m, list(col = 1:m$n, coli = 1:m$ni, copies = "once"), sigma = sigma)
  file <- file.path(out, sprintf("%s-%s-%d.csv", a[1], cn, wk)); done <- if (file.exists(file)) unique(read.csv(file)$rep) else integer()
  t0 <- Sys.time(); for (r in setdiff(reps[reps %% nw == wk %% nw], done)) { z <- one(cn, cs, m, sim, r)
    write.table(z, file, sep = ",", row.names = FALSE, append = file.exists(file), col.names = !file.exists(file)); gc(FALSE) }
  cat(cn, format(Sys.time() - t0), "\n") }
