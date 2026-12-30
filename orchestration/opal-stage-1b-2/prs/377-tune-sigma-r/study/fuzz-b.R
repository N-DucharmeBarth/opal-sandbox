# Invented relations whose bias adjustment b answers a refit with slope s: asked = v + s (b - v). As the review's fuzz2.R, with
# the old search (share always 1) and the new one: outcomes, false answers, refits, and whether the paths are the same.
suppressMessages(library(opal)); new <- opal:::.opal_sigma_search; oldlib <- "/home/user/lib-old"; ns <- loadNamespace("opal")
old <- new; e <- new.env(parent = ns); old_share <- function(share, ...) share; e$.opal_sigma_share <- old_share
sb <- ns$.opal_sigma_settle_b; environment(sb) <- e; e$.opal_sigma_settle_b <- sb; pr <- ns$.opal_sigma_probe; environment(pr) <- e; e$.opal_sigma_probe <- pr; environment(old) <- e
set.seed(7); lim <- log(c(.05, 3)); N <- 3000; out <- list()
for (i in 1:N) { n <- sample(c(30, 60, 100), 1); a <- runif(4, -.4, .4); m <- runif(4, -3.2, 1.3); w <- runif(4, .4, 1.5); l <- -runif(1, 0, .5); z <- runif(1, -3, 1)
  f <- function(v) l * (v - z) + sum(a * exp(-((v - m) / w)^2)); lag <- runif(1, 0, .2); s <- runif(1, -2.5, .9)
  ev <- function(v, state, share) { b <- state$used + share * (state$asked - state$used); asked <- min(max(v + s * (b - v), v - 1), v + 1)
    list(change = f(v) + lag * (b - v), b_change = abs(asked - b), n = n, state = list(used = b, asked = asked)) }
  st <- log(runif(1, .1, 1.5)); go <- function(se) se(ev, st, list(used = st, asked = st), lim, 1e-3, 40); r <- go(new); o <- go(old)
  g <- seq(lim[1], lim[2], length = 400); y <- vapply(g, f, 0); dn <- g[which(y[-400] > 0 & y[-1] <= 0)]
  h <- 1e-4; sl <- if (length(dn)) (f(r$value + h) - f(r$value - h)) / 2 / h else NA
  ok <- r$outcome != "settled" || (abs(f(r$value)) <= .0025 * max(1, 1) && length(dn) && min(abs(dn - r$value)) < .03)
  out[[i]] <- data.frame(s = cut(s, c(-2.5, -1, -.9, .5, .9)), new = r$outcome, old = o$outcome, ok = ok, nn = r$n_refits, no = o$n_refits, same = identical(r$path, o$path), bend = tail(r$path$b_change, 1)) }
d <- do.call(rbind, out); for (k in levels(d$s)) { cat("\nslope", k, "\n"); u <- d[d$s == k, ]; print(table(old = u$old, new = u$new)); cat("same path", sum(u$same), "of", nrow(u), "median refits", median(u$no), median(u$nn), "\n") }
cat("settled but wrong:", sum(!d$ok), " largest last b_change of settled:", max(d$bend[d$new == "settled"]), "\n")
