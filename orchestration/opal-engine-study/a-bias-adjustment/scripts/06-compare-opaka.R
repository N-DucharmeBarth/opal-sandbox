# Task 3 comparison for opaka. Output: output/06-compare-opaka.rds and printed tables.
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/00-common.R")
keys <- c("B0", "depl_term", "msy", "mean_rec", "sigma_r"); options(width = 200)
pen <- c(readRDS(file.path(OUT, "05a-opaka-mt.rds")), readRDS(file.path(OUT, "05c-opaka-mt-s-nuts.rds")))
last <- function(l) l[[length(l)]]
tab <- do.call(rbind, lapply(names(pen), function(k) { x <- pen[[k]]; mt <- grep("^mt_iter", names(x), value = TRUE)
  t(sapply(list(`pen own ramp` = x$own$qty, `pen b=1` = x$one$qty, `pen MT` = x[[last(mt)]]$qty, `pen SS3-ramp` = last(x$ramp_iters)$qty), function(q) q[keys])) |> (\(z) { rownames(z) <- paste(k, rownames(z)); z })() }))
lap <- function(v) readRDS(file.path(OUT, sprintf("02-opaka-%s.rds", v)))$qty[keys]
L <- rbind(`Laplace fixed-sigma own ramp` = lap("ramp-fix"), `Laplace fixed-sigma b=1` = lap("full-fix"), `Laplace sigma-est own ramp` = lap("ramp"), `Laplace sigma-est b=1` = lap("full"))
nf <- readRDS(file.path(OUT, "05b-opaka-nuts-fixed.rds")); nr <- readRDS(file.path(OUT, "05b-opaka-nuts-re.rds"))
nt <- function(n) { f <- function(fun) c(B0 = fun(n$Qall[, "B0"]), depl_term = fun(n$Qall[, "depl_term"]), msy = fun(n$Q[, "msy"]), mean_rec = fun(n$Q[, "mean_rec"]), sigma_r = fun(n$Qall[, "sigma_r"])); rbind(mean = f(mean), median = f(median)) }
N <- rbind(`NUTS fixed-sigma mean` = nt(nf)["mean", ], `NUTS fixed-sigma median` = nt(nf)["median", ], `NUTS sigma-free mean` = nt(nr)["mean", ], `NUTS sigma-free median` = nt(nr)["median", ])
all <- rbind(tab, L, N); print(signif(all, 5))
saveRDS(list(all = all, nuts_diag = list(fixed = nf$diag, re = nr$diag, sec = c(nf$sec, nr$sec))), file.path(OUT, "06-compare-opaka.rds"))
pc <- function(a, b) round(100 * (a / b - 1), 2)
for (ref in c("NUTS fixed-sigma mean", "NUTS fixed-sigma median", "Laplace fixed-sigma b=1")) { cat("\n% difference from", ref, "\n"); r <- all[ref, ]; print(round(100 * (sweep(all[, c("B0", "depl_term", "msy", "mean_rec")], 2, r[c("B0", "depl_term", "msy", "mean_rec")], "/") - 1), 2)[grep("^s0.520|^Laplace fixed", rownames(all)), ]) }
cat("\n% difference from NUTS sigma-free mean / Laplace sigma-est b=1\n")
for (ref in c("NUTS sigma-free mean", "Laplace sigma-est b=1")) { cat("ref", ref, "\n"); r <- all[ref, ]; print(round(100 * (sweep(all[, c("B0", "depl_term", "msy", "mean_rec")], 2, r[c("B0", "depl_term", "msy", "mean_rec")], "/") - 1), 2)[grep("^s0.304|^s0.467|^Laplace sigma", rownames(all)), ]) }
