# Review 4: weights(distribution =) on a row that already has that
# distribution. Run: OPAL_DIR=<opal checkout at 806f5c8> Rscript --no-init-file review4-respecify.R
pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE)
env <- new.env()
sys.source(file.path(Sys.getenv("OPAL_DIR"), "tests/testthat/test-config-biology.R"), env,
           toplevel.env = env)  # for bio_data(), config_quiet(), rows_of()
q <- function(x) suppressMessages(x)
show <- function(label, cfg) {
  r <- env$rows_of(cfg, "length_comp_theta")
  l <- cfg$likelihood[cfg$likelihood$component == "length_composition", ]
  cat(sprintf("%-62s dist %-22s estimate %-5s init %s origin %s\n", label,
              l$distribution[1], r$estimate, r$init, r$origin))
}
cfg <- env$config_quiet()
show("opal_config()", cfg)
# 1. DM theta fixed by the user, then weights() re-states the same distribution.
a <- q(parameter_values(cfg, "length_comp_theta", init = 5, estimate = FALSE))
show("parameter_values(init 5, estimate FALSE)", a)
a2 <- q(weights(a, "length_composition", n_cap = 500, distribution = "dirichlet_multinomial"))
show("  -> weights(n_cap 500, distribution DM)", a2)
# 2. Dirichlet theta estimated by the user, then weights() re-states it.
b <- q(weights(cfg, "length_composition", distribution = "dirichlet"))
show("weights(distribution dirichlet)", b)
b <- q(parameter_values(b, "length_comp_theta", estimate = TRUE))
show("  -> parameter_values(estimate TRUE)", b)
b2 <- q(weights(b, "length_composition", lambda = 2, distribution = "dirichlet"))
show("  -> weights(lambda 2, distribution dirichlet)", b2)
# 3. Legacy: existing row is left as is.
leg <- q(opal_config(env$bio_data(), dt = 1, catch_method = "harvest_rate", preset = "legacy"))
l1 <- q(weights(leg, "length_composition", distribution = "dirichlet_multinomial"))
l1 <- q(parameter_values(l1, "length_comp_theta", estimate = TRUE))
show("legacy: DM, estimate TRUE", l1)
show("  -> weights(distribution dirichlet)", q(weights(l1, "length_composition", distribution = "dirichlet")))
