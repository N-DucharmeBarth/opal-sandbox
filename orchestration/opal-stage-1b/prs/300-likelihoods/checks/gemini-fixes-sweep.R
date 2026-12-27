# Review of 8f2cbed5 (#300 after Gemini): composition residuals with random effects through
# .opal_engine_composition_residuals(), against own integration. Samples of the three
# distributions mixed in one model, random effect u, optionally log theta random too; later samples
# sharp and in conflict. OPALDIR: a checkout of opal.
# Rscript --no-init-file gemini-fixes-sweep.R <seed> <seconds> <u|theta> [out.rds] [stock]
# With "stock" a bin's prediction is A + B exp(u), as for a recruitment deviation; else exp(a + b u).
opal <- Sys.getenv("OPALDIR", "/home/user/opal-review300e")
suppressMessages(pkgload::load_all(opal, quiet = TRUE, helpers = FALSE))
library(testthat)
arg <- commandArgs(TRUE)
total <- function(v) {
  v[is.na(v)] <- -Inf
  if (max(v) == -Inf) return(-Inf)
  max(v) + log(sum(exp(v - max(v))))
}
# opal's residuals of `samples` (x, n, base, load, distribution, theta): logs below, at and above
# each bin, and the table. `random_theta`: SD of log theta of the last Dirichlet kind, or NULL.
shown <- function(samples, sd, random_theta = NULL, full = FALSE, at = 0, fleets = NULL) {
  K <- lengths(lapply(samples, `[[`, "x"))
  bins <- unique(K)
  end <- cumsum(K)
  distribution <- vapply(samples, `[[`, "", "distribution")
  n <- vapply(samples, function(s) as.numeric(s$n), 1)
  constants <- .opal_composition_constants(lapply(samples, `[[`, "x"), n, distribution == "dirichlet")
  records <- data.frame(record = seq_along(K), accumulator = seq_along(K), n = n,
    scheme = match(K, bins), obs_start = end - K + 1L, obs_end = end, distribution = distribution,
    constant = 0, constant_form = "proportions",
    dispersion = ifelse(distribution == "multinomial", NA, 1L), biology = match(K, bins),
    lambda = 1, fleet = paste0("f", seq_along(K)), type = "length", year = seq_along(K))
  records$cells <- constants$cells
  records$log_norm <- constants$log_norm
  biology <- lapply(bins, function(k) list(key = diag(k)))
  inputs <- list(composition_records = records, comp_obs = unlist(lapply(samples, `[[`, "x")),
                 schemes = lapply(bins, function(k) list(rebin = diag(k))),
                 random = c("u", if (!is.null(random_theta)) "log_lf_tau"))
  engine <- function(parameters, inputs) list(compositions = lapply(samples, function(s) {
    y <- if (s$stock) exp(s$base) + exp(s$load + parameters$u) else exp(s$base + s$load * parameters$u)
    dim(y) <- c(length(y), 1L)
    y
  }), biology = biology)
  mean_theta <- log(samples[[1L]]$theta)
  objective <- function(parameters, inputs) {
    walk <- engine(parameters, inputs)
    comp_obs <- inputs$comp_obs
    comp_obs <- RTMB::OBS(comp_obs)
    nll <- sum(.opal_composition_terms(comp_obs, walk, parameters, inputs)) -
      RTMB::dnorm(parameters$u, 0, sd, log = TRUE)
    if (!is.null(random_theta)) {
      nll <- nll - RTMB::dnorm(parameters$log_lf_tau, mean_theta, random_theta, log = TRUE)
    }
    nll
  }
  asked <- list()
  make <- get(".opal_predict_compositions", asNamespace("opal"))
  walk_to <- get(".opal_count_walk", asNamespace("opal"))
  local_mocked_bindings(.opal_engine = engine, .opal_engine_one_biology = function(...) NULL,
    .opal_engine_youngest_spawning = function(...) NULL,
    .opal_predict_compositions = function(...) {
      f <- make(...)
      function(k) {
        q <- f(k)
        asked <<- cbind(k = k, q)
        q
      }
    }, .opal_count_walk = function(...) if (full) .opal_reach else walk_to(...), .package = "opal")
  r <- suppressMessages(suppressWarnings(.opal_engine_composition_residuals(
    inputs, objective, list(u = at, log_lf_tau = mean_theta), fleets)))
  r$below <- r$at <- r$above <- NA_real_
  if (length(asked)) r[asked$k, c("below", "at", "above")] <- asked[c("below", "at", "above")]
  r
}
# Residual at the middle of the range of a count, from logs of the three parts.
middle <- function(below, at, above) {
  mapply(function(b, m, a) {
    if (anyNA(c(b, m, a))) return(NA_real_)
    all <- total(c(b, m, a))
    lower <- total(c(b, m + log(0.5))) - all
    upper <- total(c(a, m + log(0.5))) - all
    if (lower < upper) qnorm(lower, log.p = TRUE) else -qnorm(upper, log.p = TRUE)
  }, below, at, above)
}
# The same by integration over a grid of u (and log theta).
exact <- function(samples, sd, random_theta = NULL) {
  u <- seq(-8, 8, length.out = if (is.null(random_theta)) 6001 else 401) * sd
  g <- if (is.null(random_theta)) data.frame(u = u, t = log(samples[[1L]]$theta)) else
    expand.grid(u = u, t = log(samples[[1L]]$theta) + seq(-7, 7, length.out = 61) * random_theta)
  w <- dnorm(g$u, 0, sd, log = TRUE)
  if (!is.null(random_theta)) w <- w + dnorm(g$t, log(samples[[1L]]$theta), random_theta, log = TRUE)
  out <- NULL
  for (i in seq_along(samples)) {
    s <- samples[[i]]
    K <- length(s$x)
    y <- if (s$stock) log(exp(s$base) + exp(outer(s$load, g$u, "+"))) else s$base + outer(s$load, g$u)
    p <- exp(y - rep(apply(y, 2, max), each = K))
    p <- p / rep(colSums(p), each = K)
    for (j in seq_len(K - 1L)) {
      left <- sum(s$x[j:K])
      if (left <= 0) {
        out <- rbind(out, data.frame(record = i, bin = j, exact = NA, concentrated = NA))
        next
      }
      a <- p[j, ]
      b <- colSums(p[(j + 1L):K, , drop = FALSE])
      x <- s$x[j]
      if (s$distribution == "dirichlet") {
        a <- a * exp(g$t) * s$n
        b <- b * exp(g$t) * s$n
        lower <- pbeta(x / left, a, b, log.p = TRUE)
        upper <- pbeta(x / left, a, b, lower.tail = FALSE, log.p = TRUE)
        at <- rep(-Inf, length(a))
        d <- dbeta(x / left, a, b, log = TRUE)
      } else if (s$distribution == "multinomial") {
        q <- a / (a + b)
        lower <- pbinom(x - 1, left, q, log.p = TRUE)
        upper <- pbinom(x, left, q, lower.tail = FALSE, log.p = TRUE)
        at <- d <- dbinom(x, left, q, log = TRUE)
      } else {
        a <- a * exp(g$t)
        b <- b * exp(g$t)
        f <- function(y) lchoose(left, y) + lbeta(y + a, left - y + b) - lbeta(a, b)
        add <- function(ys) {
          v <- rep(-Inf, length(a))
          for (y in ys) {
            z <- f(y)
            m <- pmax(v, z)
            v <- ifelse(m == -Inf, -Inf, m + log(exp(v - m) + exp(z - m)))
          }
          v
        }
        lower <- add(seq_len(x) - 1)
        upper <- add(x + seq_len(left - x))
        at <- d <- f(x)
      }
      mode <- which.max(w)
      out <- rbind(out, data.frame(record = i, bin = j,
        exact = middle(total(w + lower), total(w + at), total(w + upper)),
        concentrated = if (s$distribution == "multinomial") NA else a[mode]))
      d[is.na(d)] <- -Inf
      w <- w + d
      w <- w - total(w)
    }
  }
  out
}
draw <- function(random_theta, stock) {
  sd <- sample(c(0.3, 0.7, 1.5, 3), 1)
  theta <- 10^runif(1, -2, 2.5)
  u <- rnorm(1) * sd
  same <- runif(1) < 0.6
  lapply(seq_len(sample(2:4, 1)), function(i) {
    K <- sample(3:5, 1)
    d <- sample(c("dirichlet_multinomial", "dirichlet", "multinomial"), 1, prob = c(4, 4, 3))
    base <- rnorm(K, 0, 1.5)
    load <- rnorm(K, 0, sample(c(0.5, 1.5, 3), 1))
    v <- if (same) u else rnorm(1) * sd
    p <- if (stock) exp(base) + exp(load + v) else exp(base + load * v)
    p <- p / sum(p)
    n <- switch(d, dirichlet_multinomial = sample(c(10, 40, 120), 1),
                multinomial = sample(c(20, 300, 5000), 1), dirichlet = 10^runif(1, 0, 3))
    a <- n * theta * p
    g <- if (d == "dirichlet") a else theta * p
    lg <- log(rgamma(K, g + 1)) + log(runif(K)) / g
    s <- exp(lg - max(lg))
    s <- s / sum(s)
    x <- switch(d, dirichlet = s, multinomial = as.numeric(rmultinom(1, n, p)),
                dirichlet_multinomial = as.numeric(rmultinom(1, n, s)))
    if (d == "dirichlet") {
      x <- pmax(x, 1e-12)
      x <- x / sum(x)
    }
    list(x = x, n = n, base = base, load = load, distribution = d, theta = theta, sd = sd,
         stock = stock)
  })
}
if (length(arg)) {
  set.seed(as.integer(arg[1]))
  rt <- if (arg[3] == "theta") 1 else NULL
  started <- proc.time()[3]
  r <- NULL
  cases <- list()
  while (proc.time()[3] - started < as.numeric(arg[2])) {
    s <- draw(rt, isTRUE(arg[5] == "stock"))
    keep <- .Random.seed
    sd <- s[[1]]$sd
    q <- try(shown(s, sd, rt), silent = TRUE)
    if (inherits(q, "try-error")) cat("ERROR", q) else {
      e <- exact(s, sd, rt)
      m <- merge(q, e, by = c("record", "bin"), sort = FALSE)
      m$shown <- ifelse(m$reason == "", middle(m$below, m$at, m$above), NA)
      cases[[length(cases) + 1L]] <- s
      m$case <- length(cases)
      m$distribution <- vapply(s, `[[`, "", "distribution")[m$record]
      m$sd <- sd
      m$theta <- s[[1]]$theta
      r <- rbind(r, m)
    }
    .Random.seed <- keep
  }
  if (length(arg) > 3) saveRDS(list(r = r, cases = cases), arg[4])
  cat(length(cases), "models,", nrow(r), "bins\n")
  print(table(r$distribution, r$reason))
  r <- r[!is.na(r$exact) & r$reason == "", ]
  r$error <- abs(r$shown - r$exact)
  print(tapply(r$error, r$distribution, quantile, c(0.5, 0.9, 0.99, 1)))
  print(head(r[order(-r$error), c("case", "record", "bin", "distribution", "sd", "theta", "exact", "shown", "error")], 25), digits = 3)
}
