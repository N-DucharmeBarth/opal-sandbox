# Tables of the simulations (#361): means over data sets, with Monte Carlo standard errors.
# B0 and depletion (SSB at the end / B0) relative to the truth, in %; mult: mean of
# exp(dev - b sigma^2/2) over the steps (1 = recruits on the fitted curve); mult_end and multi_end:
# the last step and the oldest age class (tied with the two before in the cases "tied").
out <- Sys.getenv("OUT", "/tmp/out361"); f <- list.files(out, "csv$", full.names = TRUE)
x <- do.call(rbind, lapply(f, function(p) cbind(model = sub("-.*", "", basename(p)), read.csv(p))))
tr <- x[x$method == "truth", ]; x <- x[x$method != "truth", ]; i <- match(paste(x$model, x$case, x$rep), paste(tr$model, tr$case, tr$rep))
x$dB0 <- 100 * (x$B0 / tr$B0[i] - 1); x$ddepl <- 100 * (x$depl / tr$depl[i] - 1); x$ddyn <- 100 * (x$dyn / tr$dyn[i] - 1); x$infeasible <- tr$infeasible[i]
write.csv(x[setdiff(names(x), "pen")], file.path(Sys.getenv("DEST", "."), "sim-replicates.csv"), row.names = FALSE)
one <- function(d) { g <- d[d$ok & d$settled, ]; ms <- function(v, k) sprintf(paste0("%.", k, "f (%.", k, "f)"), mean(v), sd(v) / sqrt(length(v)))
  data.frame(model = d$model[1], case = d$case[1], method = d$method[1], fits = nrow(d), used = nrow(g), B0 = ms(g$dB0, 1), depletion = ms(g$ddepl, 1), dynamic = ms(g$ddyn, 1),
    mult = ms(g$mult, 3), mult_end = ms(g$mult_end, 3), multi = ms(g$multi, 3), multi_end = ms(g$multi_end, 3), redrawn = sum(d$infeasible)) }
s <- do.call(rbind, lapply(split(x, list(x$method, x$case, x$model), drop = TRUE), one)); rownames(s) <- NULL
write.csv(s, file.path(Sys.getenv("DEST", "."), "sim-summary.csv"), row.names = FALSE); options(width = 220); print(s, row.names = FALSE)
