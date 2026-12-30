# The inputs of gemini-review.md (#377), against the opal in R_LIBS: Rscript repro.R <finding>...
suppressMessages(library(opal)); ns <- asNamespace("opal"); e <- new.env(parent = ns)
for (h in list.files("/home/user/opal/tests/testthat", "^helper", full.names = TRUE)) try(suppressMessages(source(h, e)), silent = TRUE)
f <- commandArgs(TRUE); environment(e$tune_fit)
main <- function() {
say <- function(...) cat(sprintf("%-4s", tag), ..., "\n")
msg <- function(z) if (inherits(z, "error")) paste0("[", class(z)[1], "] ", substr(conditionMessage(z), 1, 260)) else { r <- tuning(z); sprintf("sigma %.5f approx se %.4f se %.4f refits %d (%d)", r$sigma_r, r$approximate_se, r$se_log_sigma_r, nrow(r$path), r$n_refits) }
run <- function(...) tryCatch(tune_quiet(opal_tune_sigma_r(...)), error = identity)
srch <- function(change, value, b_change = 0, n = 100, tolerance = 1e-3) .opal_sigma_search(function(value, state, share) list(change = change(value), b_change = b_change, n = n, state = NULL), value, NULL, log(c(0.05, 3)), tolerance, 40)
for (tag in f) switch(tag,
"1" = { for (cs in list(c(4, .02, .6, 1), c(6, .05, .597, 0))) { i <- tune_data(n = as.integer(cs[1])); if (cs[4]) i$map$init_rdev_a <- factor(rep(NA, 5))
    i$data$priors <- c(i$data$priors, list(list(type = "normal", par1 = log(.6), par2 = cs[2], index = match("log_sigma_r", names(i$parameters)))))
    z <- run(tune_fit(i), "ss3", start = cs[3], check = FALSE); say("n =", cs[1], msg(z)) }
    b <- tune_base(); for (s in c(.15, .6, 1.5)) say("base from", s, msg(run(b, "ss3", start = s, check = FALSE))) },
"2" = { i <- tune_data(); d <- i$data; ip <- opaka_inputs(); d <- ip$data; p <- suppressMessages(get_parameters(d, model = "opakapaka"))
    d$priors <- Filter(function(q) q$index <= length(ip$parameters), d$priors)
    d$priors <- lapply(d$priors, function(q) { n <- names(ip$parameters)[q$index]; q$index <- match(n, names(p)); q }); d$priors <- Filter(function(q) !is.na(q$index), d$priors)
    d$catch_obs_ysf <- d$catch_obs_ysf / 50
    x <- tune_quiet(opal_fit(opal_obj(d, model = "opakapaka"), newton_steps = 5L, check = FALSE)); say("origins", unlist(x$configuration$origins), "sigma_r", exp(x$fit$parameters$log_sigma_r))
    z <- .opal_sigma_refit(log(.3), .opal_sigma_first_state(x, "f", est <- .opal_bias_check_fit(x, "f"), 1e-3), 1, "update", est, replace(.opal_bias_refit_args(x, "f"), "check", FALSE), "f")$state$x; say("one refit of the search at 0.3; origins", unlist(z$configuration$origins)); d <- z$data; d$cpue_data$se <- d$cpue_data$se * 1.01
    l <- tune_quiet(opal_build(opal_update(z, data = d))); say("after opal_update", exp(l$parameters$log_sigma_r), "origins", unlist(l$configuration$origins)) },
"3" = { r <- srch(function(v) { d <- v - log(.5); -.5 * d + 4 * d^2 - 30 * d^3 }, log(.6127)); say(r$outcome, exp(r$value), "log distance", r$value - log(.5), "refits", r$n_refits)
    r <- srch(function(v) { d <- v - log(.5); -200 * d * (d^2 - .03^2) }, log(.5) - .05); say(r$outcome, exp(r$value), "refits", r$n_refits) },
"4" = { i <- tune_data(); i$data$cpue_data$se[21] <- 1e6; b <- tune_quiet(opal_build(opal_obj(i$data, i$parameters, i$map)))$bounds
    b$upper[grep("rdev_y", names(b$upper))[20]] <- -1.5; if (!length(names(b$upper))) b$upper[21] <- -1.5
    i$parameters$rdev_y[20] <- -1.6; x <- tune_fit(i, bounds = b); z <- run(x, "ss3", check = FALSE, check_args = list(gradient_tolerance = 20)); say(msg(z))
    if (!inherits(z, "error")) { est <- .opal_bias_check_fit(z, "f"); for (tol in c(1e-3, 20)) { mt <- .opal_bias_compute(z, "f", est, FALSE, tol); say("tolerance", tol, "se", .opal_sigma_ss3_se(z, .opal_sigma_deviations(z, mt, "ss3"), tuning(z)$sigma_r, 20)$se) } 
      z2 <- z; z2$validation <- opal_check(z, gradient_tolerance = 20, stop_on_failure = FALSE)$validation; mt <- .opal_bias_compute(z2, "f", est, FALSE, 20); say("checked fit at 20: se", .opal_sigma_ss3_se(z2, .opal_sigma_deviations(z2, mt, "ss3"), tuning(z)$sigma_r, 20)$se) } },
"5" = for (w in list(c(0, 1), c(1, 1), c(0, 0), c(2, 1))) { i <- tune_data(); i$map$init_rdev_a <- factor(rep(NA, 5)); if (w[2]) i$parameters$init_rdev_a <- c(1.5, -1.5, 1.2, -1.2, 1); i$data$lambdas$init_rec <- w[1]
    say("lambda", w[1], "fixed values", w[2], msg(run(tune_fit(i), "ss3", check = FALSE))) },
"6" = for (couple in c(-.25, -.6)) { # b1 goes round, b2 lags behind the value; true slope -0.005, so the SE is 1
    ev <- function(value, state, share) { u <- state$used + share * (state$asked - state$used); a <- c(max(.1 - 3 * u[1], 0), value)
      list(change = -.005 * (value - log(.5)) + couple * (value - u[2]), b_change = max(abs(a - u)), n = 100, state = list(used = u, asked = a)) }
    r <- .opal_sigma_search(ev, log(.6), list(used = c(1, log(.6)), asked = c(1, log(.6))), log(c(.05, 3)), 1e-3, 60); say("coupling", couple, r$outcome, exp(r$value), "SE (true 1)", r$probe_se) },
"7" = { m <- function(i, ...) names(tune_messages(tryCatch(opal_fit(opal_obj(i$data, i$parameters, i$map, ...), check = FALSE, n_passes = 1L, control = list(iter.max = 1L, eval.max = 2L)), error = function(e) NULL)))
    txt <- function(i, ...) { s <- tune_messages(tryCatch(opal_fit(opal_obj(i$data, i$parameters, i$map, ...), check = FALSE, n_passes = 1L, control = list(iter.max = 1L, eval.max = 2L)), error = function(e) NULL)); if ("opal_fit_sigma_r_estimated" %in% names(s)) substring(s[["opal_fit_sigma_r_estimated"]], 100) else "silent" }
    i <- tune_data(); i$map$log_sigma_r <- NULL; say("usual:", txt(i)); say("rdev_y random:", txt(i, random = "rdev_y")); j <- i; j$data$lambdas$rec <- 0; say("lambda rec 0:", txt(j)); j$data$lambdas$init_rec <- 0; say("both 0:", txt(j)); j <- i; j$map$rdev_y <- factor(rep(1:15, each = 2)); say("shared:", txt(j)) },
"8" = { b <- tune_base(); say(msg(run(b, iter_max = 100, check = FALSE))); say(msg(run(b, n_passes = 0, check = FALSE))); say(msg(run(b, newton_steps = -1, check = FALSE))); say(msg(run(b, control = 3, check = FALSE))); say(msg(run(b, verbose = "a", check = FALSE)))
    say("bias_adjust:", tryCatch(tune_quiet(opal_bias_adjust(b, iter_max = 100)), error = function(e) paste(class(e)[1], conditionMessage(e)))) },
"9" = { i <- tune_data(); i$map$init_rdev_a <- factor(rep(NA, 5)); i$map$log_sigma_r <- NULL
    for (p in list(list(log_sigma_r = 1, log_B0 = 2, rdev_y = rep(3, 30)), list(list(log_B0 = FALSE, rdev_y = rep(FALSE, 30)), list(rdev_y = rep(FALSE, 30)), list()))) {
      x <- opal_obj(i$data, i$parameters, i$map, phases = p); x <- tune_quiet(opal_build(x)); ob <- opal_rtmb(x); x <- opal_attach_fit(x, list(par = ob$par, objective = ob$fn(ob$par), convergence = 0L), check = FALSE); say("phases:", deparse(.opal_sigma_fix(x)$phases)[1:3]) } })
}
environment(main) <- list2env(list(f = f, e = e), parent = e); main()
