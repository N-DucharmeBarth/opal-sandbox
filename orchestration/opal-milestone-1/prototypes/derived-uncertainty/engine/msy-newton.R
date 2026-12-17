# PROTOTYPE (derived-uncertainty, task 3): in-model equilibrium MSY by a fixed
# number of Newton steps. Local engine copy only; not for the fork.
#
# Equilibrium yield as a function of a scalar harvest intensity u, with fleet
# weights fixed (as opal_msy() takes them). The inputs are reduced to
#   s_a  = sum_f w_f sel_fa              (harvest-rate shape)
#   c_a  = sum_f w_f sel_fa weight_fa    (catch-weight shape)
# plus M_a, spawning_a, alpha, beta, so that the tape of Y has 4n + 3 inputs.
msy_yield <- function(p, n, seasons) {
  "[<-" <- ADoverload("[<-")
  u <- p[1]; s <- p[1 + 1:n]; cw <- p[1 + n + 1:n]; M <- p[1 + 2 * n + 1:n]
  sp <- p[1 + 3 * n + 1:n]; alpha <- p[2 + 4 * n]; beta <- p[3 + 4 * n]
  ss <- (1 - u * s) * exp(-M / seasons)                 # seasonal survival
  surv <- ss^seasons
  pr <- numeric(n) + u * 0; pr[1] <- 1
  for (a in seq_len(n - 1)) pr[a + 1] <- pr[a] * surv[a]
  pr[n] <- pr[n] / (1 - surv[n])                          # plus group
  spr <- sum(pr * sp)
  rec <- alpha - beta / spr                               # BH equilibrium recruits
  ab <- pr * rec
  yield <- u * 0
  for (k in seq_len(seasons)) { yield <- yield + u * sum(cw * ab); ab <- ab * ss }
  msy_out3(yield, sum(pr * rec * sp), rec)                    # yield, B_eq, R_eq
}
# Taped derivative machinery: dY/du and d2Y/du2 by nested AD (RTMB MakeTape).
msy_derivative_tapes <- function(p0, n, seasons) {
  Y <- RTMB::MakeTape(function(p) msy_yield(p, n, seasons)[1], p0)
  dY <- RTMB::MakeTape(function(p) Y$jacfun()(p)[1], p0)   # dY/du (scalar)
  list(Y = Y, g = dY, h = dY$jacfun())                      # h(p)[1] = d2Y/du2
}
# n_steps Newton steps on dY/du = 0 from u_start; `deriv` = "ad" or "cd"
# (central differences of Y inside the tape).
msy_newton <- function(p_rest, n, seasons, u_start, n_steps, deriv = c("ad", "cd"),
                       tapes = NULL, h_cd = 1e-4, u_max = Inf) {
  deriv <- match.arg(deriv); u <- u_start
  for (k in seq_len(n_steps)) {
    if (deriv == "ad") {
      p <- msy_pvec(u, p_rest); g <- tapes$g(p); hh <- tapes$h(p)[1]
    } else {
      yf <- function(v) msy_yield(msy_pvec(v, p_rest), n, seasons)[1]
      yp <- yf(u + h_cd); y0 <- yf(u); ym <- yf(u - h_cd)
      g <- (yp - ym) / (2 * h_cd); hh <- (yp - 2 * y0 + ym) / h_cd^2
    }
    u <- u - g / hh
    if (is.finite(u_max)) {  # smooth clamp to [1e-4, u_max] (|x| ~ sqrt(x^2 + eps), AD-safe)
      u <- 0.5 * (u + u_max - sqrt((u - u_max)^2 + 1e-12))
      u <- 0.5 * (u + 1e-4 + sqrt((u - 1e-4)^2 + 1e-12))
    }
  }
  u
}

# p = (u, rest) as one AD vector
msy_pvec <- function(u, rest) {
  "[<-" <- ADoverload("[<-")
  p <- numeric(length(rest) + 1) + u * 0
  p[1] <- u; p[1 + seq_along(rest)] <- rest
  p
}

msy_out3 <- function(a, b, c3) {
  "[<-" <- ADoverload("[<-")
  v <- numeric(3) + a * 0; v[1] <- a; v[2] <- b; v[3] <- c3; v
}
