# Task 3 comparison for io-yft: penalised fits (b=1, Methot-Taylor, SS3 ramp) vs the run's Laplace and NUTS (B0, depletion, MSY, ...)
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/00-common.R")
r <- readRDS(file.path(OUT, "03-io-yft-mt.rds")); keys <- c("B0", "R0", "depl_term", "msy", "b_msy", "term_b_bmsy", "mean_rec", "sigma_r")
last <- function(l) l[[length(l)]]
rows <- list()
for (k in names(r)) { x <- r[[k]]
  mtn <- grep("^mt_iter", names(x), value = TRUE); rows[[paste(k, "pen b=1")]] <- x$one$qty
  rows[[paste(k, "pen MT")]] <- x[[last(mtn)]]$qty; rows[[paste(k, "pen SS3-ramp")]] <- last(x$ramp_iters)$qty }
pen <- do.call(rbind, rows)[, keys]
# references from the run
S <- readRDS(file.path(REF, "02-summary-random.rds")); F1 <- readRDS(file.path(REF, "01-summary-fixed.rds"))
Qr <- readRDS(file.path(REF, "03-mcmc-random-dense-analysis.rds")); Qf <- readRDS(file.path(REF, "03-mcmc-fixed-dense-analysis.rds"))
ref <- function(Q, Qall) { f <- function(fun) c(B0 = fun(Qall[, "B0"]), R0 = fun(Q[, "R0"]), depl_term = fun(Qall[, "depl_term"]), msy = fun(Q[, "msy"]), b_msy = fun(Q[, "b_msy"]), term_b_bmsy = fun(Q[, "term_b_bmsy"]), sigma_r = fun(Q[, "sigma_r"])); rbind(mean = f(mean), median = f(median)) }
nr <- ref(Qr$Q, Qr$Qall); nf <- ref(Qf$Q, Qf$Qall)
cat("\nF1 str\n"); str(F1, 1); cat("\n")
saveRDS(list(pen = pen, laplace_point = S$point, laplace_msy = S$msy, nuts_re = nr, nuts_fixed = nf), file.path(OUT, "04-compare-io-yft.rds"))
options(width = 200); print(signif(pen, 5)); print(signif(nr, 5)); print(signif(nf, 5)); print(S$point[c("B0", "R0", "sigma_r", "depl_term")]); print(S$msy)
pc <- function(a, b) round(100 * (a / b - 1), 2)
cat("\nPercent difference of B0, depletion and MSY from the benchmarks\n")
bm <- list("NUTS fixed-sigma mean (s=0.6)" = nf["mean", ], "NUTS fixed-sigma median (s=0.6)" = nf["median", ], "NUTS RE mean" = nr["mean", ], "NUTS RE median" = nr["median", ],
           "Laplace (run)" = c(B0 = S$point[["B0"]], depl_term = S$point[["depl_term"]], msy = S$msy[["msy"]]))
for (nm in names(bm)) { cat("\n--", nm, "\n"); print(round(cbind(B0 = pc(pen[, "B0"], bm[[nm]][["B0"]]), depl = pc(pen[, "depl_term"], bm[[nm]][["depl_term"]]), msy = pc(pen[, "msy"], bm[[nm]][["msy"]])), 2)) }
