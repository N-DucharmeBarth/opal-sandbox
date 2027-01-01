# The wrapper of lib.R against opal's own engine: identity map, and a map for shared
# deviations put into the stored inputs by hand.
source("lib.R")
for (name in c("opaka", "io_yft")) {
  m <- load_model(name); s <- exp(m$par$log_sigma_r); set.seed(1)
  own <- function(inp, p) { v <- NULL; f <- function(p) opal:::.opal_engine_objective(p, inp)
    o <- MakeADFun(f, p, map = m$map, silent = TRUE); c(o$fn(o$par), 0) [1] }
  for (kind in c("identity", "shared")) {
    d <- list(col = if (kind == "identity") 1:m$n else if (name == "opaka") tie_end(m$n, 3) else per_year(m$n),
              coli = if (kind == "identity" || !m$init_free) 1:m$ni else tie_end(m$ni, 3), copies = "once")
    o <- make_tape(m, d); b <- runif(m$n); bi <- if (m$init_free) runif(m$ni) else rep(0, m$ni)
    z <- rnorm(o$K, 0, .3); zi <- if (m$init_free) rnorm(o$Ki, 0, .3) else rep(0, o$Ki)
    x <- o$par; nm <- names(x); x[nm == "z"] <- z; if (m$init_free) { x[nm == "zi"] <- zi; x[nm == "bi"] <- bi }; x[nm == "b"] <- b
    inp <- m$inputs; p <- m$par
    inp$settlement$bias_adjustment <- b; inp$initial_ages$bias_adjustment <- bi
    inp$deviation_map$entries <- data.frame(row = 1:m$n, column = o$col, weight = 1)
    inp$initial_ages$deviation <- o$coli
    p$rdev_y <- z; p$init_rdev_a <- zi; mp <- m$map; 
    f <- function(p) opal:::.opal_engine_objective(p, inp)
    e <- MakeADFun(f, p, silent = TRUE); ref <- e$fn(e$par)
    # opal's normal has 0.5 log(2 pi) per value; it also counts fixed initial deviations.
    const <- length(c(z, zi)) * 0.5 * log(2 * pi) + if (m$init_free) 0 else length(zi) * log(s)
    cat(sprintf("%s %s: opal %.8f, wrapper %.8f, difference %.1e\n", name, kind, ref, o$fn(x) + const, o$fn(x) + const - ref))
    if (kind == "shared" && name == "opaka") { # legacy count
      d$copies <- "steps"; o2 <- make_tape(m, d); p2 <- m$par; p2$rdev_y <- z[o$col]; p2$init_rdev_a <- zi[o$coli]
      inp2 <- inp; inp2$deviation_map <- m$inputs$deviation_map; inp2$initial_ages$deviation <- 1:m$ni
      e2 <- MakeADFun(function(p) opal:::.opal_engine_objective(p, inp2), p2, silent = TRUE)
      cat(sprintf("%s shared, legacy count: difference %.1e\n", name, o2$fn(x) + (m$n + m$ni) * 0.5 * log(2 * pi) - e2$fn(e2$par)))
    }
  }
}
