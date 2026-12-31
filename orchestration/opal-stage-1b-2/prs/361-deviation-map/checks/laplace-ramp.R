suppressMessages(library(opal)); library(testthat); ns <- asNamespace("opal"); e <- new.env(parent = ns)
for (f in list.files("/home/user/opal/tests/testthat", "^helper", full.names = TRUE)) try(sys.source(f, e, chdir = TRUE), silent = TRUE)
q <- function(x) suppressMessages(suppressWarnings(x)); cfg <- e$walk_config("io_yft"); p <- cfg$parameters
pen <- q(opal_fit(q(opal_obj(q(opal_setup(cfg, engine = "event_walk")))), newton_steps = 5L)); cat("penalised B0", exp(pen$fit$parameters$log_B0), "\n")
dev <- p$parameter == "recruitment_deviation"; b <- p$parameter == "recruitment_bias_adjustment"
for (how in c("one", "ramp")) { c2 <- cfg; c2$parameters$random[dev] <- TRUE; if (how == "one") c2$parameters$init[b] <- 1
  x <- q(opal_obj(q(opal_setup(c2, engine = "event_walk")))); if (how == "ramp") x$engine_inputs <- pen$engine_inputs
  o <- q(opal:::.opal_make_tape(x, pen$fit$parameters, x$map, x$random, silent = TRUE)); par <- o$par
  cat(how, "fn", system.time(o$fn(par))[[3]], "gr", system.time(o$gr(par))[[3]], length(par), "\n"); lo <- x$bounds$lower; up <- x$bounds$upper
  f <- q(nlminb(par, o$fn, o$gr, lower = lo, upper = up, control = list(iter.max = 200, eval.max = 300, trace = 10)))
  P <- o$env$parList(f$par); w <- opal:::.opal_numeric_pass(P, c(x$engine_inputs, list(parameters = P, map = x$map, random = x$random))); s <- rowSums(as.matrix(w$spawning_output))
  cat(how, "conv", f$convergence, f$message, "B0", exp(P$log_B0), "depl", tail(s, 1) / exp(P$log_B0), "max gr", max(abs(o$gr(f$par))), "\n") }
