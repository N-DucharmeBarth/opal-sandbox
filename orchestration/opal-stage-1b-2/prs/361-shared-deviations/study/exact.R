# Cases with a known answer (#361). No simulation: means of lognormals in closed form (part 1, 2, 4)
# and by integration (part 3).
options(digits = 4); set.seed(361)
ind <- function(col) { M <- matrix(0, length(col), max(col)); M[cbind(seq_along(col), col)] <- 1; M }
# Linear model of log recruitment: y = X beta + A M z + e, e ~ N(0, T). The penalised fit
# minimises (y - ...)' T^-1 (y - ...) / 2 + z' P z / 2 over beta and z. Returns Cov(z), the
# posterior variance as the inverse Hessian gives it, and Var(z hat) over data when the truth
# has log recruitment deviations with covariance S (by event).
lin <- function(X, A, M, Tinv, P, S) {
  J <- cbind(X, A %*% M); H <- t(J) %*% Tinv %*% J; k <- ncol(X); kz <- k + seq_len(ncol(M))
  H[kz, kz] <- H[kz, kz] + P; V <- solve(H); G <- (V %*% t(J) %*% Tinv)[kz, , drop = FALSE]
  list(cov = V[kz, kz, drop = FALSE], vhat = G %*% (A %*% S %*% t(A) + solve(Tinv)) %*% t(G)) }
dg <- function(M, V) diag(M %*% V %*% t(M))

cat("1. b = diag(M V0 M') - diag(M Cov M')/sigma^2, V0 = 1/(lambda copies): largest |log mean multiplier|\n")
sigma <- 0.6; n <- 12
maps <- list(identity = 1:n, pairs = rep(1:(n/2), each = 2), "last 3 tied" = c(1:(n-3), rep(n-2, 3)), "per year (4 steps)" = rep(1:3, each = 4))
res <- NULL
for (nm in names(maps)) for (lam in c(.25, 1, 4)) for (legacy in c(FALSE, TRUE)) {
  M <- ind(maps[[nm]]); cp <- if (legacy) colSums(M) else rep(1, ncol(M)); worst <- c(0, 0, 0)
  for (r in 1:50) { A <- matrix(rnorm(n * 15), 15) * rep(exp(rnorm(n)), each = 15); Tinv <- diag(1 / exp(rnorm(15, 0, 1.5)))
    V0 <- diag(sigma^2 / (lam * cp)); q <- lin(matrix(1, 15), A, M, Tinv, solve(V0), M %*% V0 %*% t(M))
    v <- dg(M, q$vhat); se2 <- dg(M, q$cov)
    new <- dg(M, V0) - se2; old <- pmax(sigma^2 - se2, 0)
    worst <- pmax(worst, c(max(abs(v - new)), max(abs(v - old)), max(v - sigma^2 * 0)) / 2) }
  res <- rbind(res, data.frame(map = nm, lambda = lam, density = if (legacy) "each step" else "once",
    formula = worst[1], methot_taylor_1_minus_s = worst[2])) }
print(res, row.names = FALSE)
cat("With a weight matrix M that is no indicator (random smooth basis):\n")
M <- matrix(rnorm(n * 4), n) / 2; A <- matrix(rnorm(n * 15), 15); V0 <- diag(4) * sigma^2
q <- lin(matrix(1, 15), A, M, diag(15), solve(V0), M %*% V0 %*% t(M)); print(max(abs(dg(M, q$vhat) - dg(M, V0) + dg(M, q$cov))))

cat("\n2. Several steps share a value in the fit, but the true deviations are independent, SD sigma (0.6).\n")
cat("s = SE^2/sigma^2 of the shared value; every step equally informed. Mean of the multiplier (1 = on the curve)\n")
tab <- expand.grid(m = 2:4, s = c(.05, .2, .5, .8, .95))
tab$b_formula <- 1 - tab$s; tab$b_needed <- with(tab, (1 - s) * (s + (1 - s) / m))
tab$mean_formula <- exp((tab$b_needed - tab$b_formula) * sigma^2 / 2)
# check of the closed form by the linear model
chk <- mapply(function(m, s) { p <- (1 / s - 1) / sigma^2 / m; M <- matrix(1, m); q <- lin(matrix(0, m, 0), diag(m), M, diag(m) * p, matrix(1 / sigma^2), diag(m) * sigma^2)
  c(q$cov / sigma^2 - s, q$vhat / sigma^2 - (1 - s) * (s + (1 - s) / m)) }, tab$m, tab$s); stopifnot(max(abs(chk)) < 1e-12)
print(tab, row.names = FALSE)

cat("\n3. Not linear: the data are the log of (recruits + others), SD tau. One deviation, known curve.\n")
cat("(others = 0 is linear: its mean is below 1 by exp(-s (1 - s) sigma^2 / 2), because the truth sits at b = 1 and the known\ncurve cannot take up the difference; with an estimated R0 it goes there: part 4.)\n")
cat("Mean over truth and data, by integration, of recruits estimated with b = 1 - SE^2/sigma^2 (SE from the Hessian)\n")
one <- function(sigma, tau, others, m = 1) {
  g <- function(n) { e <- eigen(local({ i <- 1:(n - 1); J <- matrix(0, n, n); J[cbind(i, i + 1)] <- J[cbind(i + 1, i)] <- sqrt(i); J })); list(x = e$values, w = e$vectors[1, ]^2) }
  q <- g(60); out <- 0; truth <- 0
  for (i in seq_along(q$x)) if (q$w[i] > 1e-14) for (j in seq_along(q$x)) if (q$w[i] * q$w[j] > 1e-14) {
    # truth on the curve: R = exp(z - sigma^2/2). The fit has its own b, found again until it settles.
    y <- log(exp(sigma * q$x[i] - sigma^2 / 2) + others) + tau * q$x[j]; b <- 1; z <- 0
    for (it in 1:200) { f <- function(z) (y - log(exp(z - b * sigma^2 / 2) + others))^2 / (2 * tau^2) + z^2 / (2 * sigma^2)
      z <- optimize(f, c(-6, 6) * sigma, tol = 1e-9)$minimum; h <- 1e-3; H <- (f(z + h) - 2 * f(z) + f(z - h)) / h^2
      b1 <- min(max(1 - 1 / (H * sigma^2), 0), 1); if (abs(b1 - b) < 1e-6) break; b <- (b + b1) / 2 }
    w <- q$w[i] * q$w[j]; out <- out + w * exp(z - b * sigma^2 / 2); truth <- truth + w * exp(sigma * q$x[i] - sigma^2 / 2) }
  c(mean_formula = out, truth = truth) }
r3 <- expand.grid(sigma = c(.3, .6, .9), tau = c(.1, .3), others = c(0, 1, 5))
r3 <- cbind(r3, t(mapply(one, r3$sigma, r3$tau, r3$others))); print(r3, row.names = FALSE)

cat("\n4. The curve itself (log R0 estimated), n steps each seen with error SD tau on the LOG scale, truth on the curve.\n")
cat("exact E log(R0 estimate / R0): b sigma^2/2 - sigma^2/2, so only b = prior variance is unbiased here\n")
r4 <- expand.grid(sigma = .6, tau = c(.1, .6, 1.2)); r4$s <- with(r4, 1 / (1 + sigma^2 / tau^2))
r4$R0_bias_pct_b_formula <- 100 * (exp(-r4$s * r4$sigma^2 / 2) - 1); r4$R0_bias_pct_b_1 <- 0
r4$mean_estimated_recruits_on_estimated_curve <- 1; print(r4, row.names = FALSE)
