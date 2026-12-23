knitr::opts_chunk$set(collapse = TRUE, comment = "#>", fig.width = 8, fig.height = 4.5)
options(width = 100)

library(opal)
library(ggplot2)
theme_set(theme_bw(base_size = 11) + theme(panel.grid.minor = element_blank()))

cache <- readRDS(system.file("extdata", "io_yft_new_interface_cache.rds", package = "opal"))

obs <- opal_data(io_yft_obs)
summary(obs)

plot(obs)

head(obs$catch, 3)
head(obs$compositions[obs$compositions$fleet == "llcpue", ], 3)

bio <- biology(natural_mortality = 0.6,
               growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7),
               growth_cv = 0.1,
               maturity = c(length_50 = 75, length_95 = 100),
               length_weight = c(a = 2.459e-05, b = 2.9667),
               steepness = 0.8)
bio

cfg1 <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
cfg1

summary(cfg1)

subset(cfg1$parameters, quantity == "stock_recruit",
       select = c(parameter, init, lower, upper, estimate, prior, prior_par1, origin))

setup1 <- opal_setup(cfg1)
setup1
setup1$messages[, c("phase", "kind", "id")]

fit1 <- opal_attach_fit(opal_obj(setup1), cache$part1$dirichlet_multinomial$opt)
opal_check(fit1)

plot_biomass_spawning(fit1)
plot_cpue(fit1)

opal_data_weights(fit1, cfg1)

cfg1_mn <- weights(cfg1, "length_composition", distribution = "multinomial")
subset(cfg1_mn$likelihood, component == "length_composition",
       select = c(target, distribution, origin))[1:3, ]
table(cfg1$likelihood$distribution[cfg1$likelihood$component == "length_composition"])
table(cfg1_mn$likelihood$distribution[cfg1_mn$likelihood$component == "length_composition"])
c(theta_rows_dirichlet = sum(cfg1$parameters$quantity == "composition_dispersion"),
  theta_rows_multinomial = sum(cfg1_mn$parameters$quantity == "composition_dispersion"))

data.frame(
  composition_likelihood = c("Dirichlet-multinomial (default)", "multinomial"),
  terminal_depletion = c(cache$part1$dirichlet_multinomial$terminal_depletion,
                         cache$part1$multinomial$terminal_depletion))

d <- io_yft_data                      # SS3's biology at the 28 quarterly age classes
bio_ss3 <- biology(
  natural_mortality = d$M * 4,        # SS3's value per quarter; biology() takes it per year
  growth = c(L1 = 22, L2 = 145, k = 0.455, A1 = 0.25, A2 = 7),   # mean length (cm) at the first
                                      # and last age class, K per year, ages in years
  growth_cv = 0.1,                    # CV of length at age (required: no default)
  maturity = d$maturity, fecundity = d$fecundity, weight = d$weight,
  spawning_potential = d$spawning_potential,   # SS3's maturity x fecundity at age
  length_weight = c(a = d$lw_a, b = d$lw_b),
  steepness = 0.8, sigma_r = 0.6)     # SS3: h = 0.8, sigma_R = 0.6
cfg_r <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio_ss3)

fisheries <- obs$fleets$fleet[obs$fleets$type == "fishery"]
var_adjust <- setNames(d$lf_var_adjust[1:16], fisheries)   # SS3's variance adjustment per fleet
# multinomial for every fleet (default: Dirichlet-multinomial); this also drops the theta rows
cfg_r <- weights(cfg_r, "length_composition", distribution = "multinomial")
# one value per fleet: the 15 fleets with compositions
cfg_r <- weights(cfg_r, "length_composition",
                 var_adjust = var_adjust[intersect(fisheries, obs$compositions$fleet)])
# the index's size compositions are not fitted here (default: fitted, tails accumulated)
cfg_r <- weights(cfg_r, "length_composition", "llcpue", use = FALSE)
subset(cfg_r$likelihood, component == "length_composition")[1:3,
       c("target", "use", "distribution", "var_adjust")]

cfg_r <- vary(cfg_r, "catchability", "llcpue", by = by_seasons())
subset(cfg_r$versions, quantity == "catchability")[, c("quantity", "version", "form")]

asymptotic <- c("fishing_ll_1", "fishing_ll_2", "fishing_ll_4", "fishing_ps_4")
cfg_r <- form(cfg_r, "selectivity_length", setdiff(fisheries, asymptotic),
              form = "double_normal")
cfg_r <- parameter_values(cfg_r, "selectivity", version = "fishing_other_4", index = 4,
                          estimate = FALSE)
subset(cfg_r$parameters, parameter == "selectivity" & version == "fishing_other_4" &
         index <= 4)[, c("version", "index", "init", "estimate")]

cfg_r <- vary(cfg_r, "selectivity_length", c("fishing_trol_2", "fishing_trol_4"),
              by = by_mirror("fishing_trol_1"))
subset(cfg_r$version_map, quantity == "selectivity_length" &
         target %in% c("fishing_trol_1", "fishing_trol_2", "fishing_trol_4"))[
  , c("target", "version")]

k_mult <- cfg_r$parameters[cfg_r$parameters$parameter == "growth_k", ][rep(1, 9), ]
k_mult$parameter <- "growth_k_multiplier"
k_mult$index <- 2:10                                    # age classes with a multiplier
k_mult$init <- c(0.5, 0.75, 1, 1, 1, 1.8, 1.8, 1.2, 1.2)  # SS3's K multipliers
k_mult$prior <- "none"; k_mult$prior_par1 <- k_mult$prior_par2 <- NA_real_
k_mult$origin <- "user"
cfg_r$parameters <- rbind(cfg_r$parameters, k_mult)
rownames(cfg_r$parameters) <- NULL
cfg_r <- setting(cfg_r, "growth_plus_group", "ss3_approximation")
subset(cfg_r$parameters, parameter == "growth_k_multiplier")[1:3,
       c("parameter", "index", "init", "estimate")]

ramp <- get_bias_adj_vector(1:256, do_rec_bias_ramp = TRUE,
                            bias_years = c(-29.7273, 156.6903, 246.8297, 253.2922),
                            max_bias_adj = 0.7107)
cfg_r <- parameter_values(cfg_r, "recruitment_bias_adjustment", init = ramp)

setup_r <- opal_setup(cfg_r)

fit_r <- opal_attach_fit(opal_obj(setup_r), cache$refined$opt)
opal_check(fit_r)

cache$refined$comparison

plot_biomass_spawning(fit_r)

cfg_pope <- opal_config(io_yft_obs, dt = 0.25, catch_method = "pope", biology = bio)
tryCatch(opal_setup(cfg_pope), error = function(e) cat(conditionMessage(e), "\n"))
