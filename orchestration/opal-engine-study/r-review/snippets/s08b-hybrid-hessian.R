# Claim 8, a cheaper alternative to a full sdreport: Hessian of the Laplace marginal = Schur complement everywhere except the
# log_sigma_r row/column, which is replaced by a central finite difference of the Laplace gradient (2 gradient calls).
source("00-common.R")
s <- readRDS(file.path(IO, "02b-re-warm-sd.rds")); sd <- s$sd; full <- s$par
m <- io_pen(); map <- m$map; map$log_sigma_r <- NULL
oj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = map, silent = TRUE)
H <- oj$he(full); H <- (H + t(H)) / 2; V <- solve(H); fx <- which(names(oj$par) != "rdev_y"); Hs <- solve(V[fx, fx])   # Schur complement
p <- m$parameters; p$rdev_y <- full[names(full) == "rdev_y"]
ol <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = p, map = map, random = "rdev_y", silent = TRUE)
th <- sd$par.fixed; k <- which(names(th) == "log_sigma_r"); h <- 1e-3
t <- system.time({ gp <- { e <- th; e[k] <- e[k] + h; as.vector(ol$gr(e)) }; gm <- { e <- th; e[k] <- e[k] - h; as.vector(ol$gr(e)) } })[[3]]
row <- (gp - gm) / (2 * h); Hh <- Hs; Hh[k, ] <- row; Hh[, k] <- row
cat(sprintf("2 Laplace gradient calls %.0f s; d2/dlogsigma2: Schur %.2f, Laplace (FD) %.2f, sdreport-implied %.2f\n", t, Hs[k, k], row[k], solve(sd$cov.fixed)[k, k]))
se <- function(M) sqrt(diag(solve(M)))
cat(sprintf("SE log_sigma_r: Schur %.4f | hybrid %.4f | sdreport %.4f\n", se(Hs)[k], se(Hh)[k], sqrt(sd$cov.fixed[k, k])))
r <- se(Hh) / sqrt(diag(sd$cov.fixed)); cat(sprintf("hybrid/sdreport SE ratio over all fixed effects: median %.3f range %.3f-%.3f\n", median(r), min(r), max(r)))
