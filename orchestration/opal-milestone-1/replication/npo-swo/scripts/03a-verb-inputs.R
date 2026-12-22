# Copied from the handover review (sandbox branch claude/opal-milestone-1-handover-review) with the library path and output directory made configurable.
# Handover review, part 1. NPO swordfish B7: run the sandbox SS3 converter once
# and keep only what a user would have: observations, biology values and SS3's
# selectivity estimates. Nothing here uses the stage 1a interface; script 01
# builds the model from this file's output.
# Run: R --no-init-file -f 00-npo-swo-inputs.R   (from anywhere)
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(data.table); library(magrittr); library(opal); library(r4ss); library(yaml)})
proj_dir = "/home/user/opal-sandbox"
out_dir  = Sys.getenv("HR_OUT", "/tmp/hr320")
invisible(sapply(list.files(file.path(proj_dir, "shared", "ss3-to-opal"), pattern = "\\.[Rr]$", full.names = TRUE), source))
cfg = ss3_read_config(file.path(proj_dir, "case-studies/npo-swo/config/npo-swo-b7.yaml"))
converted = ss3_to_opal(cfg, dir_root = proj_dir)
cfg_mid = cfg; cfg_mid$bio$endgrowth$length_basis = "Mid"
converted_mid = ss3_to_opal(cfg_mid, dir_root = proj_dir)
d = converted$data; fish = converted$meta$fisheries
ss3_fleet_f = c(fish$extract_fleets, fish$index_map$ss3_fleet)
nm = converted$meta$dims$.fleet_names[ss3_fleet_f]
yrs = cfg$time$first_ts:cfg$time$last_ts
pars_ss3 = as.data.table(converted$ss3$rep$parameters)
types = as.data.frame(converted$ss3$ctl$size_selex_types)
out = list(
  fleet_names = nm, ss3_fleet = ss3_fleet_f, years = yrs, n_fishery_catch = length(fish$extract_fleets),
  catch = d$catch_obs_ysf, catch_units_f = d$catch_units_f,
  cpue = as.data.table(d$cpue_data), index_map = fish$index_map,
  lf = as.data.table(converted$lf), lf_var_adjust = converted$meta$lf_var_adjust,
  len = list(lower = d$len_lower, upper = d$len_upper, mid = d$len_mid),
  age = d$age_a, M = d$M, maturity = d$maturity, weight = d$weight, fecundity = d$fecundity,
  spawning_potential = d$spawning_potential, lw = c(a = d$lw_a, b = d$lw_b),
  growth_mid = converted_mid$parameters[c("log_L1", "log_L2", "log_k", "log_CV1", "log_CV2")],
  A1 = d$A1, A2 = d$A2,
  par0 = converted$parameters[c("log_B0", "log_h", "log_sigma_r", "rdev_y", "init_rdev_a", "log_init_F_f", "log_cpue_q")],
  sel_ss3_pars = pars_ss3[grepl("^Size_|^AgeSel", Label), .(Label, Value, Min, Max, Active_Cnt)],
  size_selex_types = types, mirror = cfg$selectivity$mirror, estimate = cfg$selectivity$estimate,
  init_F = ss3_init_F(converted$ss3), bias_adj = d$bias_adj_y, init_bias_adj = d$init_bias_adj_a,
  ss3_ssb = as.data.table(converted$ss3$rep$timeseries)[Era == "TIME", .(Yr, SpawnBio)],
  ss3_sizeselex = as.data.table(converted$ss3$rep$sizeselex)[Factor == "Lsel" & Yr == 2021],
  data_names = names(d))
saveRDS(out, file.path(out_dir, "npo-swo-inputs.rds"))
str(out, max.level = 1)
print(data.table(i = seq_along(nm), name = nm, ss3 = ss3_fleet_f, units = d$catch_units_f, sel_type = d$sel_type_f))
print(out$cpue[, .N, by = .(fishery, units)]); print(out$lf[, .(n = uniqueN(year)), by = fishery])
print(names(d)); print(d$min_age); print(unlist(d[c("n_year","n_season","n_age","n_len","n_fishery","n_index","first_yr","first_yr_catch")]))
