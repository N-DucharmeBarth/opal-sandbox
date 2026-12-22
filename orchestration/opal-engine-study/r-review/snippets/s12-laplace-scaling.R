# Claim 12: how the Laplace inner cost grows with the number of random effects on the same tape. The last k deviations
# of io-yft are random (the others fixed at the penalised values), sigma_R fixed; build, first random-effect Hessian,
# one Laplace objective from the penalised deviations, peak memory. One k per process: Rscript s12-laplace-scaling.R k
source("00-common.R"); k <- as.integer(commandArgs(TRUE)[1])
m <- io_pen(); p <- m$parameters; n <- length(p$rdev_y); map <- m$map
mr <- if (is.null(map$rdev_y)) seq_len(n) else as.integer(as.character(map$rdev_y)); fixidx <- seq_len(n - k)
# split rdev_y: fix the first n-k via the map is not possible for a random vector, so map them to NA (held at the penalised values)
mr[fixidx] <- NA; map$rdev_y <- factor(mr)
hwm <- function() as.numeric(sub("kB", "", grep("VmHWM", readLines("/proc/self/status"), value = TRUE) |> sub(pattern = "VmHWM:", replacement = ""))) / 1024^2
tb <- system.time(ob <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = p, map = map, random = "rdev_y", silent = TRUE))[[3]]
th <- ob$par
ts <- system.time(Hs <- ob$env$spHess(ob$env$par, random = TRUE))[[3]]
tf <- system.time(v <- ob$fn(th))[[3]]; tg <- system.time(g <- ob$gr(th))[[3]]
dens <- Matrix::nnzero(Matrix::tril(Hs)) / (k * (k + 1) / 2)
cat(sprintf("k %4d: build %5.1f s, first spHess %6.1f s, Laplace fn %6.1f s, gr %6.1f s, Hessian density %.1f%%, peak memory %.2f GB, objective %.4f\n",
  k, tb, ts, tf, tg, 100 * dens, hwm(), v))
