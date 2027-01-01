suppressMessages(library(opal)); library(testthat); ns <- asNamespace("opal"); e <- new.env(parent = ns)
for (f in list.files("/home/user/opal/tests/testthat", "^helper", full.names = TRUE)) try(sys.source(f, e, chdir = TRUE), silent = TRUE)
q <- function(x) suppressMessages(suppressWarnings(x)); cfg <- e$setup_legacy_config("opakapaka")
fit <- lapply(c(old = "0.2.0", new = "event_walk"), function(en) q(opal_fit(q(opal_obj(q(opal_setup(cfg, engine = en)))), newton_steps = 5L)))
B0 <- function(x) exp(x$fit$parameters$log_B0)
print(vapply(fit, B0, 1), digits = 12)
mt <- lapply(fit, methot_taylor_ramp); print(max(abs(mt$old$b_y - mt$new$recruitment$bias_adjustment))); print(max(abs(mt$old$b_a - mt$new$initial$bias_adjustment))); print(head(mt$new$recruitment, 3)); str(mt$new$ramp)
for (form in c("values", "ramp")) { t <- lapply(fit, function(x) { s <- system.time(y <- opal_bias_adjust(x, form = form, max_refits = 5)); cat(s[[3]], "s refits", y$fit$diagnostics$bias_adjustment$n_refits, "\n"); y }); print(vapply(t, B0, 1), digits = 12) }
y <- t$new; again <- q(opal_setup(y$config, engine = "event_walk")); z <- q(opal_obj(again))
print(identical(z$engine_inputs, y$engine_inputs)); print(all.equal(z$engine_inputs, y$engine_inputs)); print(identical(z$identity$target, y$identity$target)); print(all.equal(z$parameters, y$parameters))
for (m in c("update", "ss3")) { t <- lapply(fit, function(x) { s <- system.time(y <- opal_tune_sigma_r(x, method = m)); cat(s[[3]], "s\n"); y }); print(vapply(t, function(x) c(B0(x), exp(x$fit$parameters$log_sigma_r), x$fit$diagnostics$sigma_r_tuning$se_log_sigma_r), numeric(3)), digits = 10) }
y <- t$new; again <- opal_setup(y$config, engine = "event_walk"); z <- q(opal_obj(again)); print(all.equal(z$engine_inputs, y$engine_inputs)); print(identical(z$identity$target, y$identity$target)); print(all.equal(z[c("parameters","map","bounds")], y[c("parameters","map","bounds")]))
