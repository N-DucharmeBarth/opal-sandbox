# a small invented stock: 30 years, one fishery, one survey index, length comps
set.seed(1)
yrs <- 1991:2020; A <- 15; ages <- 1:A
M <- 0.3; h <- 0.8; R0 <- 1e6; Linf <- 80; k <- 0.25; t0 <- -0.5; cv <- 0.1
La <- Linf * (1 - exp(-k * (ages - t0))); Wa <- 1e-5 * La^3
mat <- plogis((La - 45) / 4); selF <- plogis((La - 40) / 4); selS <- plogis((La - 25) / 3)
N0 <- R0 * exp(-M * (ages - 1)); N0[A] <- N0[A] / (1 - exp(-M)); S0 <- sum(N0 * Wa * mat)
N <- N0; Fy <- c(seq(0.02, 0.35, length = 20), seq(0.35, 0.15, length = 10))
dev <- rnorm(30, 0, 0.4); out <- list()
bins <- seq(10, 100, 5); plen <- function(Na, sel) { p <- sapply(ages, function(a) diff(pnorm(bins, La[a], cv * La[a])));  as.vector(p %*% (Na * sel)) }
for (i in seq_along(yrs)) {
  U <- 1 - exp(-Fy[i]); Cw <- sum(N * Wa * selF * U)
  idx <- 1e-6 * sum(N * selS) * exp(rnorm(1, 0, 0.15))
  pf <- plen(N, selF); ps <- plen(N, selS)
  out[[i]] <- list(C = Cw, I = idx, lf = rmultinom(1, 100, pf)[, 1], ls = rmultinom(1, 80, ps)[, 1])
  S <- sum(N * Wa * mat); N <- N * (1 - selF * U) * exp(-M)
  R <- 4 * h * R0 * S / (S0 * (1 - h) + S * (5 * h - 1)) * exp(dev[i] - 0.08)
  N <- c(R, N[1:(A - 2)], N[A - 1] + N[A])
}
catch <- data.frame(fleet = "trawl", year = yrs, value = round(sapply(out, `[[`, "C") / 1000, 1), units = "t")
indices <- data.frame(index = "survey", fleet = "survey", year = yrs, month = 7, value = round(sapply(out, `[[`, "I"), 3), cv = 0.15)
comp <- function(f, nm, ys) do.call(rbind, lapply(ys, function(i) data.frame(fleet = f, type = "length", year = yrs[i], bin_lower = head(bins, -1), bin_upper = bins[-1], count = out[[i]][[nm]])))
compositions <- rbind(comp("trawl", "lf", 6:30), comp("survey", "ls", seq(2, 30, 2)))
saveRDS(list(catch = catch, indices = indices, compositions = compositions, S0 = S0/1000), "mydata.rds")
print(head(catch)); print(head(indices)); cat("true B0 (t):", S0/1000, "\n")
