# Question 5 (#361): sigma_r of penalised fits by the two rules of opal_tune_sigma_r(), with shared
# deviations. Rscript tune.R <case> <from> <to> <worker> <workers>. K distinct estimates z_k with
# standard errors; c_k steps use z_k; the density counts w_k = 1 (once) or c_k (legacy).
#   update: sigma^2 = sum_k w_k (z_k^2 + SE_k^2) / K, with var() + mean(z)^2 -> var() as today
#   ss3:    slope = sum_k (1 - w_k SE_k^2 / sigma^2) - sum_k w_k z_k^2 / sigma^2 + slope of the rest
# "steps": the same with every step counted (sums over steps), for comparison.
source("lib.R"); a <- commandArgs(TRUE); reps <- as.integer(a[2]):as.integer(a[3]); reps <- reps[reps %% as.integer(a[5]) == as.integer(a[4]) %% as.integer(a[5])]
cs <- list(tied = list(k = "tied", cp = "once"), tied20 = list(k = "tied20", cp = "once"), pairs = list(k = "pairs", cp = "once"), leg = list(k = "pairs", cp = "steps"), id = list(k = "id", cp = "once"))[[a[1]]]
m <- load_model("opaka"); s0 <- 0.6; true <- 0.6; n <- m$n; na <- m$ni
mp <- switch(cs$k, id = list(1:n, 1:na), tied = list(tie_end(n, 3), tie_end(na, 3)), tied20 = list(tie_end(n, 20), tie_end(na, 20)), pairs = list(per_year(n, 2), per_year(na, 2)))
d <- list(col = mp[[1]], coli = mp[[2]], copies = cs$cp)
sim <- make_tape(m, list(col = 1:n, coli = 1:na, copies = "once"), sigma = s0); k <- 1:n
steps <- c(tabulate(d$col), tabulate(d$coli))
# The tape has sigma = s0. Another sigma: lambda = (s0 / sigma)^2, b sigma^2 / s0^2 as the tape's b.
tune <- function(o, ti, x, count, rule, sigma = 0.6) {
  w <- if (cs$cp == "steps") steps else rep(1, length(steps)); V <- o$V0; at <- c(ti$z, ti$zi); first <- c(match(seq_len(o$K), o$col), n + match(seq_len(o$Ki), o$coli))
  isb <- c(which(ti$nm == "b"), which(ti$nm == "bi")); hist <- NULL; b <- V
  for (it in 1:40) { lam <- (s0 / sigma)^2; e <- b * sigma^2 / s0^2
    f <- fit_pen(o, ti, keep_recruits(o, ti, x, e[k], e[-k], s0), e[k], e[-k], lam); if (!f$ok) return(c(NA, it)); x <- f$par
    z <- f$par[at]; se2 <- f$se[at]^2; bnew <- pmin(pmax(V - se2[c(o$col, o$K + o$coli)] / sigma^2, 0), V)
    cnt <- if (count == "steps") steps else rep(1, length(z)); K <- sum(cnt)
    if (rule == "update") { ch <- log(sum(cnt * w * (z - mean(rep(z, cnt)))^2 + cnt * w * se2) / K) / 2 - log(sigma)
    } else { g <- as.vector(o$gr(f$par)); rest <- sum(2 * e * g[isb])
      ch <- -(sum(cnt * bnew[first] * w) - sum(cnt * w * z^2) / sigma^2 + rest) / (2 * K) }
    db <- max(abs(bnew - b)); hist <- rbind(hist, c(log(sigma), ch)); j <- nrow(hist)
    if (abs(ch) < 5e-4 && db < 2e-3) return(c(sigma, it))
    step <- ch; if (j > 2 && abs(diff(hist[j - 1:0, 1])) > 1e-4) { sl <- diff(hist[j - 1:0, 2]) / diff(hist[j - 1:0, 1]); if (is.finite(sl) && sl < -0.02) step <- -ch / sl }
    sigma <- exp(log(sigma) + max(min(step, 0.5), -0.5)); if (sigma < .05 || sigma > 3) return(c(NA, it)); b <- bnew }
  c(NA, 40) }
out <- file.path(Sys.getenv("OUT", "/tmp/out361t")); dir.create(out, FALSE, TRUE); file <- file.path(out, sprintf("%s-%s.csv", a[1], a[4]))
for (r in reps) { set.seed(361000 + r); w <- if (cs$cp == "steps") steps else rep(1, length(steps)); sd <- true / sqrt(w)
  sd <- c(sd[seq_len(max(d$col))][d$col], sd[-seq_len(max(d$col))][d$coli])
  repeat { u <- rnorm(n)[match(d$col, d$col)] * sd[k]; ui <- rnorm(na)[match(d$coli, d$coli)] * sd[-k]
    dat <- simulate_data(m, sim, u, ui, s0, sd[k]^2 / 2, sd[-k]^2 / 2); if (dat$r$pen < 1e-8) break }
  o <- make_tape(m, d, dat$index_obs, dat$comp_obs, sigma = s0); ti <- tape_info(m, o)
  for (rule in c("update", "ss3")) for (count in if (cs$k == "id") "once" else c("once", "steps")) { v <- tune(o, ti, o$par, count, rule)
    write.table(data.frame(case = a[1], rep = r, rule = rule, count = count, sigma = v[1], refits = v[2]), file, sep = ",", row.names = FALSE, append = file.exists(file), col.names = !file.exists(file)) } }
