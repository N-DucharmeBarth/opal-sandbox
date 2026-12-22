# Claims 9-10: recompute rank-normalised R-hat, bulk/tail ESS (posterior package, Vehtari et al. 2021) and post-warm-up
# divergences from the stored draws of the io-yft run's NUTS (03-mcmc-*-dense.rds), compare with SparseNUTS's monitor,
# and look at the parameters that drive non-convergence and at the draws' position relative to opal's bounds.
source("00-common.R"); suppressPackageStartupMessages(library(posterior))
m <- io_pen(); bnd <- m$bounds
for (tag in c("fixed", "random")) {
  x <- readRDS(file.path(IO, sprintf("03-mcmc-%s-dense.rds", tag)))$res; nw <- x$warmup
  S <- x$samples; np <- dim(S)[3] - 1L
  post <- S[(nw + 1):dim(S)[1], , seq_len(np), drop = FALSE]
  dr <- posterior::as_draws_array(aperm(post, c(1, 2, 3)))
  sm <- posterior::summarise_draws(dr, "rhat", "ess_bulk", "ess_tail")
  smw <- posterior::summarise_draws(posterior::as_draws_array(S[, , seq_len(np), drop = FALSE]), "rhat", "ess_bulk")
  div <- sapply(x$sampler_params, function(z) sum(z[-seq_len(nw), "divergent__"]))
  divw <- sapply(x$sampler_params, function(z) sum(z[seq_len(nw), "divergent__"]))
  mon <- as.data.frame(x$monitor)
  cat(sprintf("\n[%s] chains %d, post-warm-up draws %d each; divergences post-warm-up %s (total %d = %.2f%%), in warm-up %s\n", tag, dim(S)[2], dim(post)[1],
    paste(div, collapse = ","), sum(div), 100 * sum(div) / prod(dim(post)[1:2]), paste(divw, collapse = ",")))
  cat(sprintf("  posterior (post-warm-up): max rhat %.3f, min bulk ESS %.1f, min tail ESS %.1f, n rhat > 1.01: %d\n", max(sm$rhat), min(sm$ess_bulk), min(sm$ess_tail), sum(sm$rhat > 1.01)))
  cat(sprintf("  SparseNUTS monitor:       max rhat %.3f, min bulk ESS %.1f, min tail ESS %.1f\n", max(mon$rhat[seq_len(np)]), min(mon$ess_bulk[seq_len(np)]), min(mon$ess_tail[seq_len(np)])))
  cat(sprintf("  (if warm-up were included: max rhat %.3f, min bulk ESS %.1f)\n", max(smw$rhat), min(smw$ess_bulk)))
  cat("  max |posterior - monitor| rhat:", signif(max(abs(sm$rhat - mon$rhat[seq_len(np)])), 3), " ess_bulk:", signif(max(abs(sm$ess_bulk - mon$ess_bulk[seq_len(np)])), 3), "\n")
  print(head(as.data.frame(sm[order(-sm$rhat), ]), 6), digits = 4)
  # per-chain means of the worst parameter: a stuck chain or a slow drift?
  w <- sm$variable[which.max(sm$rhat)]; j <- match(w, dimnames(S)[[3]])
  cat("  worst", w, "per-chain mean:", round(apply(post[, , j], 2, mean), 3), " sd:", round(apply(post[, , j], 2, sd), 3), "\n")
  # draws outside opal's optimiser bounds (fixed model only has the same parameter layout as the stored bounds)
  nm <- dimnames(S)[[3]][seq_len(np)]; i <- match(nm, names(bnd$lower))
  if (sum(!is.na(i)) > 0) {
    lo <- bnd$lower[i]; up <- bnd$upper[i]; dm <- matrix(post, ncol = np)
    out <- sweep(dm, 2, lo, "<") | sweep(dm, 2, up, ">"); out[is.na(out)] <- FALSE
    cat(sprintf("  draws with any parameter outside opal's bounds: %d of %d (%.1f%%); parameters involved: %s\n", sum(rowSums(out) > 0), nrow(dm), 100 * mean(rowSums(out) > 0),
      paste(nm[colSums(out) > 0], collapse = " ")))
  }
  if (tag == "random") { k <- match("log_sigma_r", dimnames(S)[[3]]); ls <- as.vector(post[, , k])
    cat(sprintf("  log_sigma_r posterior mean %.4f sd %.4f; sigma_R mean %.4f median %.4f\n", mean(ls), sd(ls), mean(exp(ls)), median(exp(ls)))) }
}
