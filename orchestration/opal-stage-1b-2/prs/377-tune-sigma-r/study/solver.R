# The search of the prototype. evaluate(x, state) refits with log(sigma_r) = x and
# returns list(ok, r = log(implied / used), db = largest change of b, state).
search_sigma <- function(evaluate, x, state, lim, tol = 1e-3, max_refits = 60, secant = TRUE, max_step = log(2)) {
  path <- NULL; x0 <- r0 <- NA; m <- NA; at_limit <- 0L
  done <- function(why) list(why = why, sigma = if (why == "settled") exp(x) else NA, last = exp(x), n = nrow(path), path = path, state = state, slope = m)
  for (k in seq_len(max_refits)) {
    e <- evaluate(x, state); if (!e$ok) { path <- rbind(path, data.frame(s = exp(x), r = NA, db = NA, m = NA)); return(done("failed")) }
    state <- e$state; r <- e$r
    if (!is.na(x0) && abs(x - x0) > 1e-6) m <- (r - r0) / (x - x0)
    path <- rbind(path, data.frame(s = exp(x), r = r, db = e$db, m = m))
    good <- !is.na(m) && m < 0
    dist <- if (good) abs(r / m) else Inf
    if (e$db <= tol && dist <= tol) return(done("settled"))
    out <- (x <= lim[1] && r < 0) || (x >= lim[2] && r > 0)
    at_limit <- if (out) at_limit + 1L else 0L
    if (at_limit >= 2L) return(done(if (r < 0) "collapsed" else "upper"))
    step <- if (secant && good) -r / m else r
    if (is.na(x0) && secant && abs(step) < .05) step <- if (step < 0) -.05 else .05
    step <- max(min(step, max_step), -max_step)
    x0 <- x; r0 <- r; x <- min(max(x + step, lim[1]), lim[2])
  }
  done("not settled")
}
