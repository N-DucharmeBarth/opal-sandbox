# Bins design note (#241/#243), prototype 2: tape cost of the mapping.
#
# A prediction matrix P [n_obs x n_len] (AD; exp of parameters times a fixed
# pattern, standing in for catch-at-age %*% t(ALK)) is mapped onto each
# observation's bins in four ways:
#   A  0.2.0: one dense R_s %*% p per observation row (plain matmul)
#   B  batched: one atomic product per (fleet, scheme) group, P_g %*% t(R_s)
#   C  index sets: aligned mappings as sums over contiguous model bins
#      (no multiplications), dense rows only where a bin is split
#   D  as B but with RTMB's plain matmul (scalar ops)
# Two layouts: io_yft-like (n_len 50, 16 fleets, ~1500 samples on the model
# grid, one coarse scheme) and epo-bet-like (n_len 100 of 2 cm, ~1300 2 cm
# samples plus 400 10 cm samples).
#
# Run: Rscript --no-init-file cost.R  -> cost.csv

suppressPackageStartupMessages({ library(RTMB); library(opal) })
here <- tryCatch(dirname(normalizePath(sys.frame(1)$ofile)), error = function(e) ".")
set.seed(1)

pool_matrix <- function(grid, edges) {
  e <- edges; e[1] <- min(e[1], grid[1]); e[length(e)] <- max(e[length(e)], tail(grid, 1))
  rebin_matrix(grid, e)
}

layout <- function(n_len, width, groups) {
  # groups: list of (n_obs, edges) per fleet
  grid <- seq(0, by = width, length.out = n_len + 1)
  lapply(groups, function(g) list(n = g$n, R = pool_matrix(grid, g$edges)))
}

io_like <- function() {
  grid <- seq(0, by = 4, length.out = 51)
  g <- lapply(1:16, function(f) list(n = 90, edges = grid))
  g[[17]] <- list(n = 60, edges = seq(0, 200, by = 20))     # coarse scheme
  g[[18]] <- list(n = 40, edges = grid[c(1, 6:46, 51)])     # pooled tails
  list(n_len = 50, groups = layout(50, 4, g))
}
epo_like <- function() {
  grid <- seq(0, by = 2, length.out = 101)
  g <- lapply(1:10, function(f) list(n = 130, edges = grid))
  g[[11]] <- list(n = 200, edges = seq(0, 200, by = 10))
  g[[12]] <- list(n = 200, edges = c(seq(0, 190, by = 10), 200))
  g[[13]] <- list(n = 30, edges = seq(1, 199, by = 3))       # misaligned
  list(n_len = 100, groups = layout(100, 2, g))
}

# index-set form of an aligned 0/1 matrix: first and last model bin per row
index_sets <- function(R) {
  if (!all(R %in% c(0, 1))) return(NULL)
  t(apply(R, 1, function(r) range(which(r == 1))))
}

run <- function(name, lay) {
  n_len <- lay$n_len
  n_obs <- sum(vapply(lay$groups, `[[`, 0, "n"))
  pattern <- matrix(runif(n_obs * n_len), n_obs, n_len)
  theta <- rnorm(n_len, 0, 0.1)
  obs <- lapply(lay$groups, function(g) matrix(rpois(g$n * nrow(g$R), 5), g$n))
  forms <- list(
    A = function(theta) {
      P <- pattern * rep(exp(theta), each = n_obs); off <- 0; s <- 0
      for (k in seq_along(lay$groups)) { g <- lay$groups[[k]]
        for (i in seq_len(g$n)) { p <- c(g$R %*% P[off + i, ]); p <- p / sum(p)
          s <- s - sum(obs[[k]][i, ] * log(p)) }
        off <- off + g$n }
      s },
    B = function(theta) {
      P <- pattern * rep(exp(theta), each = n_obs); off <- 0; s <- 0
      for (k in seq_along(lay$groups)) { g <- lay$groups[[k]]
        Q <- opal:::.opal_matmul(P[off + seq_len(g$n), , drop = FALSE], t(g$R))
        Q <- Q / rowSums(Q); s <- s - sum(obs[[k]] * log(Q)); off <- off + g$n }
      s },
    C = function(theta) {
      P <- pattern * rep(exp(theta), each = n_obs); off <- 0; s <- 0
      for (k in seq_along(lay$groups)) { g <- lay$groups[[k]]
        rows <- P[off + seq_len(g$n), , drop = FALSE]
        is <- index_sets(g$R)
        Q <- if (is.null(is)) opal:::.opal_matmul(rows, t(g$R)) else {
          if (all(is[, 1] == is[, 2])) rows[, is[, 1], drop = FALSE] else
            do.call(cbind, lapply(seq_len(nrow(is)), function(j)
              if (is[j, 1] == is[j, 2]) rows[, is[j, 1]] else
                rowSums(rows[, is[j, 1]:is[j, 2], drop = FALSE]))) }
        Q <- Q / rowSums(Q); s <- s - sum(obs[[k]] * log(Q)); off <- off + g$n }
      s },
    D = function(theta) {
      P <- pattern * rep(exp(theta), each = n_obs); off <- 0; s <- 0
      for (k in seq_along(lay$groups)) { g <- lay$groups[[k]]
        Q <- P[off + seq_len(g$n), , drop = FALSE] %*% t(g$R)
        Q <- Q / rowSums(Q); s <- s - sum(obs[[k]] * log(Q)); off <- off + g$n }
      s })
  vals <- vapply(forms, function(f) f(theta), 0)
  do.call(rbind, lapply(names(forms), function(nm) {
    t0 <- Sys.time()
    obj <- MakeADFun(function(p) forms[[nm]](p$theta), list(theta = theta), silent = TRUE)
    build <- as.numeric(Sys.time() - t0, units = "secs")
    gr <- system.time(for (r in 1:200) obj$gr(theta))[["elapsed"]] / 200
    data.frame(layout = name, form = nm, n_obs = n_obs,
               n_matrices = length(unique(lapply(lay$groups, `[[`, "R"))),
               objective_diff = vals[[nm]] - vals[["A"]],
               build_s = round(build, 2), gr_ms = round(1000 * gr, 2))
  }))
}

res <- rbind(run("io_yft-like", io_like()), run("epo_bet-like", epo_like()))
print(res, row.names = FALSE)
write.csv(res, file.path(here, "cost.csv"), row.names = FALSE)
