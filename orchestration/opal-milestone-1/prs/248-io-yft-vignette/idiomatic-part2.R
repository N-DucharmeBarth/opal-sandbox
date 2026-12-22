# Idiomatic Part 2 for the Indian Ocean yellowfin article (#248 usability review).
#
# A C2-like model written as a new user would write it on opal dev (5911102):
# no exact-replication constraint, only exported functions. Run from anywhere:
#   Rscript --no-init-file idiomatic-part2.R [variant] [out.rds]
# variant "logistic" (default): the four fisheries C2 makes asymptotic by fixing
#   double-normal parameters are logistic; "double_normal": as C2, all 16 double
#   normal with the plateau and descending width fixed at C2's values.
library(opal)
args <- commandArgs(trailingOnly = TRUE)
variant <- if (length(args)) args[1] else "logistic"

## ---- config ---------------------------------------------------------------
obs <- opal_data(io_yft_obs)                       # data unchanged; setup rebins the 198 cm edge
d <- io_yft_data                                   # SS3's biology at age, as stored by opal 0.2.0
p <- io_yft_parameters
bio <- biology(
  natural_mortality = d$M * 4,                     # per year
  growth = c(L1 = exp(p$log_L1), L2 = exp(p$log_L2), k = exp(p$log_k) * 4, A1 = 0.25, A2 = 7),
  growth_cv = exp(p$log_CV1),
  maturity = d$maturity, fecundity = d$fecundity, weight = d$weight,
  spawning_potential = d$spawning_potential,
  length_weight = c(a = d$lw_a, b = d$lw_b),
  steepness = 0.8, sigma_r = exp(p$log_sigma_r))
cfg <- opal_config(obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)

# Compositions: multinomial with SS3's variance adjustments; the index fleet's
# size compositions are not fitted.
fisheries <- obs$fleets$fleet[obs$fleets$type == "fishery"]
var_adjust <- setNames(d$lf_var_adjust[1:16], fisheries)
cfg <- weights(cfg, "length_composition", distribution = "multinomial")
for (f in intersect(fisheries, obs$compositions$fleet)) {            # GAP 1: var_adjust takes one number
  cfg <- weights(cfg, "length_composition", f, var_adjust = var_adjust[[f]])
}
cfg <- weights(cfg, "length_composition", "llcpue", use = FALSE)

# Catchability: one per quarter.
cfg <- vary(cfg, "catchability", "llcpue", by = by_seasons())

# Selectivity: double normal, asymptotic for three longline fisheries and one
# purse seine; the troll fisheries share one curve.
asymptotic <- c("fishing_ll_1", "fishing_ll_2", "fishing_ll_4", "fishing_ps_4")
if (variant == "logistic") {
  cfg <- form(cfg, "selectivity_length", setdiff(fisheries, asymptotic), form = "double_normal")
} else {
  cfg <- form(cfg, "selectivity_length", fisheries, form = "double_normal")
  cfg <- parameter_values(cfg, "selectivity", version = asymptotic, index = 2, init = 3.5,
                          estimate = FALSE)        # slot 2: plateau width (GAP 3: slots by number)
  cfg <- parameter_values(cfg, "selectivity", version = asymptotic, index = 4, init = -3.8,
                          estimate = FALSE)        # slot 4: descending width
}
cfg <- parameter_values(cfg, "selectivity", version = "fishing_other_4", index = 4,
                        estimate = FALSE)
cfg <- vary(cfg, "selectivity_length", "fishing_trol_2", by = by_mirror("fishing_trol_1"))
cfg <- vary(cfg, "selectivity_length", "fishing_trol_4", by = by_mirror("fishing_trol_1"))

# Growth: SS3's age-specific K (multipliers at age classes 2-10).
# GAP 2: no verb or biology() argument writes these rows.
k_mult <- cfg$parameters[cfg$parameters$parameter == "growth_k", ][rep(1, 9), ]
k_mult$parameter <- "growth_k_multiplier"
k_mult$index <- 2:10
k_mult$init <- c(0.5, 0.75, 1, 1, 1, 1.8, 1.8, 1.2, 1.2)
k_mult$prior <- "none"; k_mult$prior_par1 <- k_mult$prior_par2 <- NA_real_
k_mult$origin <- "user"
cfg$parameters <- rbind(cfg$parameters, k_mult)
cfg <- setting(cfg, "growth_plus_group", "ss3_approximation")

# Recruitment bias adjustment: SS3's ramp (break points in model steps; GAP 4).
ramp <- get_bias_adj_vector(1:256, do_rec_bias_ramp = TRUE,
                            bias_years = c(-29.7273, 156.6903, 246.8297, 253.2922),
                            max_bias_adj = 0.7107)
cfg <- parameter_values(cfg, "recruitment_bias_adjustment", init = ramp)
## ---- end config -----------------------------------------------------------

setup <- opal_setup(cfg)
fit <- opal_fit(opal_obj(setup), newton_steps = 5L)
print(opal_check(fit))

rep <- opal_report(fit)
terms <- c("lp_cpue", "lp_lf", "lp_rec", "lp_init_rec", "lp_penalty")
result <- list(
  variant = variant,
  n_par = length(fit$fit$opt$par),
  objective = fit$fit$opt$objective,
  max_gradient = fit$validation$fit$metrics$max_gradient,
  passes = isTRUE(fit$validation$fit$passes),
  B0 = rep$B0,
  terminal_depletion = rep$static_depletion_y[length(rep$static_depletion_y) - 1L],
  terms = vapply(terms, function(n) sum(rep[[n]]), numeric(1)),
  messages = setup$messages[, c("phase", "kind", "id")])
str(result)
if (length(args) > 1) saveRDS(list(result = result, cfg = cfg), args[2])
