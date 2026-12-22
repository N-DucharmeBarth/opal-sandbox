# Usage: Rscript 02-cost-yft.R <basis: full|ar5|ar9|spl> <r>   -- cost of io-yft (k = 256) at fixed parameters
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank/scripts/00-common.R")
a <- commandArgs(TRUE); type <- a[1]; r <- as.integer(a[2]); set.seed(1)
x <- suppressMessages(yft_x(TRUE))
if (type != "full") { B <- make_basis(type, 256, r); x <- with_basis(x, B, project(B, x$parameters$rdev_y)) }
cost_measure(x, sprintf("yft-%s-%03d", type, ifelse(type == "full", 256, r)))
