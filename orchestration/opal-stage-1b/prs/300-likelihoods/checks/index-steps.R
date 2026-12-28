# How wrong opal 0.2.4's index residuals of fits with random effects are, and why:
#   steps    opal's value minus the Laplace density integrated on a fine grid
#   Laplace  that integral minus the exact residual
# Rscript --no-init-file index-steps.R > index-steps.txt
# Needs opal 0.2.4 (main-into-dev-0.2.4, 4a95fe00) in OPAL_024, RTMB 2.0, TMB 1.9.25.
suppressMessages(pkgload::load_all(Sys.getenv("OPAL_024", "/home/user/opal-review300c"),
                                   quiet = TRUE))
options(width = 150)
total <- function(v) max(v) + log(sum(exp(v - max(v))))
z_of <- function(lower, upper) {
  if (lower < upper) qnorm(lower, log.p = TRUE) else -qnorm(upper, log.p = TRUE)
}
quiet <- function(x) suppressWarnings(suppressMessages(x))
shift <- function() opal:::.opal_osa_scale$index_shift
today <- function(object, k) {
  quiet(object$fn())
  # It leaves its shift on the observations of the object.
  y <- object$env$obs$cpue_log_obs
  on.exit(object$env$obs$cpue_log_obs <- y)
  quiet(opal:::.opal_osa_index(object, k))$residual
}
# The same Laplace density of value `k` given those before it, at fixed steps of `h`, and its
# integral by the trapezium rule: no wide steps, no spline.
fine <- function(object, k, h, ytol = 20) {
  quiet(object$fn())
  slice <- NULL
  old <- options(show.error.messages = FALSE)
  on.exit(options(old))
  profile <- TMB::tmbprofile
  testthat::with_mocked_bindings(
    # Only the points are used, so RTMB's own integral of them may fail.
    try(quiet(RTMB::oneStepPredict(object, "cpue_log_obs", method = "oneStepGeneric",
      discrete = FALSE, subset = k, conditional = seq_len(k - 1L), seed = NULL,
      trace = FALSE, h = h, adaptive = FALSE, ytol = ytol, maxit = 20000)), silent = TRUE),
    # oneStepPredict() sets the defaults of `ytol` and `ystep` on the function it finds.
    tmbprofile = function(..., ytol, ystep) {
      slice <<- profile(..., ytol = ytol, ystep = ystep)
    }, .package = "TMB")
  s <- slice[order(slice[[1]]), ]
  s <- s[!duplicated(s[[1]]) & is.finite(s[[2]]), ]
  x <- s[[1]]
  y <- object$env$obs$cpue_log_obs[k]
  d <- exp(-(s[[2]] - min(s[[2]])))
  part <- diff(x) * (head(d, -1) + d[-1]) / 2
  low <- x[-1] <= y + 1e-9
  c(z = z_of(log(sum(part[low])) - log(sum(part)), log(sum(part[!low])) - log(sum(part))),
    jump = max(abs(diff(s[[2]]))))
}

# 1. One value, one random effect --------------------------------------------------------
# y ~ N(m(u), sd), m(u) = log(1 - s + s exp(u)), u ~ N(0, su).
one <- function(sd, su, s, z) {
  m <- function(u) log(1 - s + s * exp(u))
  u <- seq(-9, 9, length.out = 20001) * su
  w <- dnorm(u, 0, su, log = TRUE)
  w <- w - total(w)
  exact <- function(y) z_of(total(w + pnorm(y, m(u), sd, log.p = TRUE)),
                            total(w + pnorm(y, m(u), sd, lower.tail = FALSE, log.p = TRUE)))
  # Laplace density on a fine grid of y, at the lowest of the inner minima.
  g <- seq(log(1 - s) - 10 * sd, m(7 * su), by = sd / 6)
  start <- seq(-8, 8, length.out = 1601) * su
  f <- function(u, y) (y - m(u))^2 / 2 / sd^2 + u^2 / 2 / su^2
  v <- vapply(g, function(y) start[which.min(f(start, y))], 1)
  p <- function(u) s * exp(u) / (1 - s + s * exp(u))
  d1 <- function(u) -(g - m(u)) * p(u) / sd^2 + u / su^2
  d2 <- function(u) p(u)^2 / sd^2 - (g - m(u)) * p(u) * (1 - p(u)) / sd^2 + 1 / su^2
  for (i in 1:30) {
    step <- d1(v) / pmax(d2(v), 1e-3 / su^2)
    v <- v - pmin(pmax(step, -0.02 * su), 0.02 * su)
  }
  dens <- exp(-f(v, g)) / sqrt(d2(v))
  part <- (head(dens, -1) + dens[-1]) / 2
  below <- c(0, cumsum(part))
  above <- rev(c(0, cumsum(rev(part))))
  do.call(rbind, lapply(z, function(target) {
    y <- uniroot(function(y) exact(y) - target, range(g), tol = 1e-9)$root
    laplace <- z_of(log(approx(g, below, y)$y / sum(part)), log(approx(g, above, y)$y / sum(part)))
    cpue_log_obs <- y
    object <- RTMB::MakeADFun(function(parameters) {
      cpue_log_obs <- RTMB::OBS(cpue_log_obs)
      -RTMB::dnorm(cpue_log_obs, m(parameters$u) + shift(), sd, log = TRUE) -
        RTMB::dnorm(parameters$u, 0, su, log = TRUE)
    }, list(u = 0), random = "u", silent = TRUE)
    data.frame(sd, su, s, exact = target, laplace, today = today(object, 1L))
  }))
}
show <- function(title, r, value) {
  cat("\n", title, "\n", sep = "")
  print(tapply(value, list("index SD" = r$sd, "effect SD" = r$su), identity, simplify = TRUE),
        quote = FALSE, right = TRUE)
}
cell <- function(r, v) {
  k <- aggregate(v, r[c("sd", "su")], function(e) {
    e[is.na(e)] <- Inf
    sprintf("%.2f (%.0f%%)", max(abs(e)), 100 * mean(abs(e) > 0.1))
  })
  k
}
part1 <- function() {
  r <- expand.grid(s = c(0.5, 0.8, 0.95), su = c(0.4, 0.6, 0.8, 1, 1.2, 1.4),
                   sd = c(0.02, 0.05, 0.1, 0.15, 0.2, 0.3))
  r <- do.call(rbind, Map(one, r$sd, r$su, r$s, MoreArgs = list(z = c(-1, 0, 1, 2, 3))))
  r$steps <- r$today - r$laplace
  r$approximation <- r$laplace - r$exact
  cat("1. ONE VALUE, ONE RANDOM EFFECT\n", nrow(r), "cases, 15 in each cell;",
      "largest error (share above 0.1). Blank residuals:", sum(is.na(r$today)), "\n")
  k <- cell(r, r$steps); show("Steps: today minus Laplace", k, k$x)
  k <- cell(r, r$approximation); show("Approximation: Laplace minus exact", k, k$x)
  k <- cell(r, r$today - r$exact); show("Both: today minus exact", k, k$x)
  cat("\nCases with a step error above 0.1:\n")
  print(round(r[which(abs(r$steps) > 0.1), ], 3), row.names = FALSE)
  cat("\nBy s and exact residual, number of cases above 0.1 (steps):\n")
  print(xtabs((abs(steps) > 0.1) ~ s + exact, r))
}
# The same on a dense grid of s and residuals, since a hit depends on where a step lands.
part1b <- function() {
  r <- expand.grid(s = seq(0.5, 0.95, by = 0.05), su = c(0.6, 0.8, 1, 1.2, 1.4),
                   sd = c(0.02, 0.05, 0.1, 0.15, 0.2))
  r <- do.call(rbind, Map(one, r$sd, r$su, r$s, MoreArgs = list(z = seq(-1, 3, by = 0.25))))
  r$steps <- r$today - r$laplace
  cat("\n1b. THE SAME, DENSE GRID\n", nrow(r), "cases, 170 in each cell: s 0.5 to 0.95 by 0.05,",
      "exact residual -1 to 3 by 0.25. Blank:", sum(is.na(r$today)), "\n")
  k <- cell(r, r$steps); show("Steps: today minus Laplace", k, k$x)
  cat("\nExact residual between -1 and 1, but above 2 today, by index SD and effect SD:\n")
  print(xtabs((abs(exact) <= 1 & abs(today) > 2) ~ sd + su, r))
  w <- r[abs(r$steps) > 0.1, ]
  cat("\nThe ten largest of", nrow(w), "above 0.1; signs of the errors:",
      sum(w$steps > 0), "up,", sum(w$steps < 0), "down\n")
  print(round(head(w[order(-abs(w$steps)), 1:7], 10), 3), row.names = FALSE)
}

# 2. A small opal model ------------------------------------------------------------------
# The test helper's model with 12 years, random recruitment deviations, no compositions and
# an index centred on its years. `ages`: the index sees all ages alike (1 to 5), or recruits
# only (age 1). Exact residuals from `n` draws of the deviations, the values before as weights.
opal_index <- function(sigma, sd, ages = 1:5, seed = 1, n_year = 12L) {
  data <- make_opal_fit_data()
  data$n_year <- data$last_yr <- n_year
  data$catch_obs_ysf <- array(rep(c(100, 200), each = n_year), c(n_year, 1, 2))
  data$sel_fa_external <- matrix(0, data$n_fishery, data$n_age)
  data$sel_fa_external[, ages] <- 1
  data$cpue_data <- data.frame(ts = seq_len(n_year), fishery = 1L, value = 1, se = sd, units = 1L)
  parameters <- make_opal_fit_parameters(data)
  parameters$log_h <- log(0.75)
  parameters$log_B0 <- 17
  parameters$log_sigma_r <- log(sigma)
  parameters$log_cpue_tau <- -20
  parameters$log_cpue_omega <- 0
  map <- make_opal_fit_map(parameters)
  map$rdev_y <- NULL
  build <- function(data, random) {
    opal_rtmb(quiet(opal_obj(data, parameters, map, random = random,
                             bounds = list(lower = c(log_B0 = 13), upper = c(log_B0 = 22)))))
  }
  free <- build(data, character())
  at <- which(names(free$par) == "rdev_y")
  predict <- function(u) {
    p <- free$par
    p[at] <- u
    log(free$report(p)$cpue_pred)
  }
  set.seed(seed)
  data$cpue_data$value <- exp(predict(rnorm(n_year, 0, sigma)) + rnorm(n_year, 0, sd))
  list(object = build(data, "rdev_y"), y = log(data$cpue_data$value), predict = predict,
       sigma = sigma, sd = sd, n_year = n_year)
}
draw_opal <- function(m, draws = 20000) {
  set.seed(99)
  half <- matrix(rnorm(draws / 2 * m$n_year, 0, m$sigma), ncol = m$n_year)
  t(apply(rbind(half, -half), 1, m$predict))
}
exact_opal <- function(m, k, p) {
  draws <- nrow(p)
  lw <- numeric(draws)
  out <- NULL
  for (i in seq_len(max(k))) {
    w <- exp(lw - max(lw))
    below <- pnorm(m$y[i], p[, i], m$sd)
    q <- sum(w * below) / sum(w)
    se <- sqrt(sum(w^2 * (below - q)^2)) / sum(w) / dnorm(qnorm(q))
    out <- rbind(out, c(exact = qnorm(q), mc = se))
    lw <- lw + dnorm(m$y[i], p[, i], m$sd, log = TRUE)
  }
  out[k, , drop = FALSE]
}
part2 <- function() {
  r <- NULL
  for (ages in list(1:5, 1L)) for (sigma in c(0.4, 0.6, 1)) {
    p <- draw_opal(opal_index(sigma, 0.1, ages))
    for (sd in c(0.05, 0.1, 0.3)) for (seed in 1:3) {
      m <- opal_index(sigma, sd, ages, seed)
      e <- exact_opal(m, 1:3, p)
      a <- today(m$object, 1:3)
      for (k in 1:3) {
        f <- fine(m$object, k, h = sd / 8)
        r <- rbind(r, data.frame(ages = paste(range(ages), collapse = "-"), sd, su = sigma, seed, k,
                                 exact = e[k, 1], mc = e[k, 2], laplace = f[["z"]], today = a[k],
                                 jump = f[["jump"]]))
      }
    }
  }
  r$steps <- r$today - r$laplace
  r$approximation <- r$laplace - r$exact
  cat("\n2. A SMALL OPAL MODEL: 12 years, 12 random recruitment deviations, centred index\n",
      "First three residuals of 3 data sets. `exact` from 20000 draws (`mc`: its standard error);",
      "\n `jump`: the largest change of the Laplace objective between two points sd / 8 apart.\n")
  for (a in unique(r$ages)) {
    q <- r[r$ages == a, ]
    cat("\nAges in the index:", a, "\n")
    k <- cell(q, q$steps); show("Steps: today minus Laplace", k, k$x)
    k <- cell(q, q$approximation); show("Approximation: Laplace minus exact", k, k$x)
  }
  cat("\nResiduals with a step error above 0.05 or an approximation error above 0.2:\n")
  print(cbind(r[1], round(r[-1], 3))[abs(r$steps) > 0.05 | abs(r$approximation) > 0.2, ],
        row.names = FALSE)
}

# 3a. Several random effects on one value ------------------------------------------------
# m(u) = log(1 - s + s sum(a_k exp(u_k))), u_k ~ N(0, su), sum(a) = 1. The sum is
# integrated on a grid, two at a time. With `slope`, an effect of N(0, slope) is added to the
# mean too, as a deviation of catchability would be.
mixture <- function(x, w, a) {
  v <- as.vector(outer(a * x, (1 - a) * x, "+"))
  p <- as.vector(outer(w, w))
  g <- seq(min(log(v)), max(log(v)), length.out = length(x))
  b <- findInterval(log(v), g, rightmost.closed = TRUE)
  w <- as.vector(tapply(p, factor(b, seq_along(g)), sum, default = 0))
  mean <- as.vector(tapply(p * v, factor(b, seq_along(g)), sum, default = 0)) / w
  list(x = mean[w > 0], w = w[w > 0])
}
part3a <- function() {
  r <- NULL
  for (sd in c(0.02, 0.05, 0.1)) for (su in c(0.8, 1, 1.4)) for (s in c(0.6, 0.8)) {
    u <- seq(-7, 7, length.out = 3001) * su
    d <- list(x = exp(u), w = dnorm(u, 0, su) / sum(dnorm(u, 0, su)))
    for (setting in list(c(1, 0), c(1, 0.1), c(2, 0), c(4, 0))) {
      K <- setting[1]
      slope <- setting[2]
      q <- d
      a <- list(1, c(0.6, 0.4), NULL, c(0.42, 0.28, 0.18, 0.12))[[K]]
      if (K > 1) q <- mixture(q$x, q$w, 0.6)
      if (K > 2) q <- mixture(q$x, q$w, 0.7)
      mu <- log(1 - s + s * q$x)
      sum_sd <- sqrt(sd^2 + slope^2)
      for (z in c(-1, 0, 1, 2)) {
        exact <- function(y) sum(q$w * pnorm(y, mu, sum_sd)) - pnorm(z)
        y <- uniroot(exact, range(mu) + c(-1, 1), tol = 1e-10)$root
        cpue_log_obs <- y
        joint <- function(u) {
          mean <- log(1 - s + s * sum(a * exp(u[seq_len(K)]))) + if (slope > 0) slope * u[K + 1] else 0
          (y - mean)^2 / 2 / sd^2 + sum(u^2 / 2 / c(rep(su, K), if (slope > 0) 1)^2)
        }
        start <- optim(numeric(K + (slope > 0)), joint, method = "BFGS")$par
        object <- RTMB::MakeADFun(function(parameters) {
          cpue_log_obs <- RTMB::OBS(cpue_log_obs)
          u <- parameters$u
          mean <- log(1 - s + s * sum(a * exp(u[seq_len(K)])))
          if (slope > 0) mean <- mean + slope * u[K + 1]
          -RTMB::dnorm(cpue_log_obs, mean + shift(), sd, log = TRUE) -
            sum(RTMB::dnorm(u, 0, c(rep(su, K), if (slope > 0) 1), log = TRUE))
        }, list(u = start), random = "u", silent = TRUE)
        f <- fine(object, 1L, sd / 8)
        r <- rbind(r, data.frame(K, slope, sd, su, s, exact = z, laplace = f[["z"]],
                                 today = today(object, 1L), jump = f[["jump"]]))
      }
    }
  }
  r$steps <- r$today - r$laplace
  r$approximation <- r$laplace - r$exact
  cat("\n3a. SEVERAL RANDOM EFFECTS ON ONE VALUE\n",
      "K effects of SD su share the part s of the biomass; slope: SD of an added effect on the",
      "mean itself.\n s 0.6 and 0.8, exact residual -1, 0, 1, 2: 8 cases in each cell\n")
  for (i in unique(paste(r$K, r$slope))) {
    q <- r[paste(r$K, r$slope) == i, ]
    cat("\nK =", q$K[1], " slope =", q$slope[1], "\n")
    k <- cell(q, q$steps); show("Steps: today minus Laplace", k, k$x)
    k <- cell(q, q$approximation); show("Approximation: Laplace minus exact", k, k$x)
  }
}

# 3b. A value given many before it -------------------------------------------------------
# B_t = (1 - s) B_(t-1) + s exp(u_t), B_0 = 1, y_t ~ N(log B_t, sd), 12 years. The exact
# residuals come from the distribution of B_t given y_1..y_(t-1), carried forward on a grid.
filter_exact <- function(y, sd, su, s) {
  u <- seq(-6, 6, length.out = 301) * su
  pu <- dnorm(u, 0, su) / sum(dnorm(u, 0, su))
  size <- min(0.004, sd / 8)
  b <- 1
  w <- 1
  out <- numeric(length(y))
  for (t in seq_along(y)) {
    v <- as.vector(outer((1 - s) * b, s * exp(u), "+"))
    p <- as.vector(outer(w, pu))
    bin <- round(log(v) / size)
    mass <- rowsum(cbind(p, p * v), bin)
    b <- mass[, 2] / mass[, 1]
    w <- mass[, 1]
    out[t] <- z_of(total(log(w) + pnorm(y[t], log(b), sd, log.p = TRUE)),
                   total(log(w) + pnorm(y[t], log(b), sd, lower.tail = FALSE, log.p = TRUE)))
    w <- w * exp(dnorm(y[t], log(b), sd, log = TRUE))
    keep <- w > 1e-14 * max(w)
    b <- b[keep]
    w <- w[keep] / sum(w[keep])
  }
  out
}
part3b <- function() {
  r <- NULL
  n <- 12L
  for (sd in c(0.05, 0.1, 0.2)) for (su in c(0.6, 1, 1.4)) for (s in c(0.4, 0.8)) for (seed in 1:2) {
    set.seed(seed)
    b <- Reduce(function(b, u) (1 - s) * b + s * exp(u), rnorm(n, 0, su), 1, accumulate = TRUE)[-1]
    cpue_log_obs <- log(b) + rnorm(n, 0, sd)
    y <- cpue_log_obs
    object <- RTMB::MakeADFun(function(parameters) {
      cpue_log_obs <- RTMB::OBS(cpue_log_obs)
      u <- parameters$u
      b <- 1
      out <- -sum(RTMB::dnorm(u, 0, su, log = TRUE))
      for (t in seq_len(n)) {
        b <- (1 - s) * b + s * exp(u[t])
        out <- out - RTMB::dnorm(cpue_log_obs[t], log(b) + shift(), sd, log = TRUE)
      }
      out
    }, list(u = numeric(n)), random = "u", silent = TRUE)
    f <- vapply(seq_len(n), function(k) fine(object, k, sd / 8), numeric(2))
    r <- rbind(r, data.frame(sd, su, s, seed, t = seq_len(n), exact = filter_exact(y, sd, su, s),
                             laplace = f["z", ], today = today(object, seq_len(n)),
                             jump = f["jump", ]))
  }
  r$steps <- r$today - r$laplace
  r$approximation <- r$laplace - r$exact
  cat("\n3b. A SERIES OF 12 VALUES, A RANDOM EFFECT A YEAR\n",
      "Each value given all before it; 2 series for s = 0.4 and for 0.8: 48 residuals in each",
      "cell. Blank:", sum(is.na(r$today)), "\n")
  k <- cell(r, r$steps); show("Steps: today minus Laplace", k, k$x)
  k <- cell(r, r$approximation); show("Approximation: Laplace minus exact", k, k$x)
  for (name in c("first value", "values 2 to 12")) {
    q <- r[(r$t == 1) == (name == "first value"), ]
    cat("\n", name, ": above 0.1 by steps ", sum(abs(q$steps) > 0.1, na.rm = TRUE),
        ", by approximation ", sum(abs(q$approximation) > 0.1, na.rm = TRUE), ", of ", nrow(q), "\n",
        sep = "")
  }
  w <- r[which(abs(r$steps) > 0.1), ]
  cat("\nStep errors above 0.1 (the 15 largest):\n")
  print(round(head(w[order(-abs(w$steps)), ], 15), 3), row.names = FALSE)
}

for (part in strsplit(Sys.getenv("PART", "1,1b,3a,3b,2"), ",")[[1]]) {
  get(paste0("part", part))()
}
