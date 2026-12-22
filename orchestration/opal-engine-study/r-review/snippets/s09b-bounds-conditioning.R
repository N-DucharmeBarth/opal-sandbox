# Claim 9: what do draws outside opal's bounds imply? opal's priors on the selectivity and DM-dispersion parameters are proper
# (normal, sd 2), so the unbounded run samples a proper posterior. If the bounds are read as part of the model (truncated
# priors), the bounded posterior is the unbounded one conditioned on the box, so the in-box subset of the draws is an exact
# sample from it (rejection). Compare B0 and terminal depletion on all draws and on the in-box draws.
source("00-common.R"); m <- io_pen(); bnd <- m$bounds
pr <- m$data$priors; cat("priors:", paste(sprintf("%s ~ %s(sd %s)", names(pr), sapply(pr, `[[`, "type"), sapply(pr, function(z) paste(unique(z$par2), collapse = ","))), collapse = "; "), "\n")
for (tag in c("fixed", "random")) {
  x <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense.rds", tag)))$res; nw <- x$warmup; S <- x$samples; np <- dim(S)[3] - 1L
  post <- S[(nw + 1):dim(S)[1], , seq_len(np), drop = FALSE]; dm <- matrix(post, ncol = np); nm <- dimnames(S)[[3]][seq_len(np)]
  i <- match(nm, names(bnd$lower)); lo <- bnd$lower[i]; up <- bnd$upper[i]; lo[is.na(lo)] <- -Inf; up[is.na(up)] <- Inf
  inb <- rowSums(sweep(dm, 2, lo, "<") | sweep(dm, 2, up, ">")) == 0
  Q <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense-analysis.rds", tag)))$Qall; stopifnot(nrow(Q) == nrow(dm))
  f <- function(v) sprintf("mean %.4g sd %.3g", mean(v), sd(v))
  cat(sprintf("[%s] in-box draws %d of %d (%.1f%%)\n  B0 all: %s | in box: %s | shift %.2f%% (%.2f posterior SD)\n  depletion all: %s | in box: %s | shift %.2f%% (%.2f SD)\n",
    tag, sum(inb), length(inb), 100 * mean(inb), f(Q[, 1]), f(Q[inb, 1]), 100 * (mean(Q[inb, 1]) / mean(Q[, 1]) - 1), (mean(Q[inb, 1]) - mean(Q[, 1])) / sd(Q[, 1]),
    f(Q[, 2]), f(Q[inb, 2]), 100 * (mean(Q[inb, 2]) / mean(Q[, 2]) - 1), (mean(Q[inb, 2]) - mean(Q[, 2])) / sd(Q[, 2])))
  ## correlations of the out-of-box parameters with B0 and depletion
  ob <- which(colSums(sweep(dm, 2, lo, "<") | sweep(dm, 2, up, ">")) > 0)
  cc <- cor(dm[, ob], Q); cat("  max |cor| of an out-of-box parameter with B0, depletion:", round(apply(abs(cc), 2, max), 3), "\n")
}
