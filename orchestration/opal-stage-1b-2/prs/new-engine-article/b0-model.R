library(opal); options(width=150)
yrs <- 1949:2023; fl <- c("commercial","noncommercial","research")
catch <- data.frame(fleet=rep(fl[1:2],each=75), year=rep(yrs,2), value=c(opaka_data$catch_obs_ysf[,1,1:2]), units="t")
idx <- with(opaka_data$cpue_data, data.frame(index=c("cpue","survey")[index], fleet=fl[fishery], year=year, month=month, value=value, sd_log=0.1, units="t"))
lf <- with(opaka_lf, data.frame(fleet=fl[fishery], type="length", year=year, month=month, bin_lower=bin, bin_upper=bin+5, count=value))
dat <- opal_data(catch=catch, indices=idx, compositions=lf)
bio <- biology(natural_mortality=0.135, growth=c(L1=6,L2=67.5,k=0.242,A1=0,A2=43), growth_cv=0.085,
  maturity=data.frame(length=opaka_data$len_bin_start+5*(0:16)+2.5, value=opaka_data$maturity),
  length_weight=c(a=opaka_data$lw_a,b=opaka_data$lw_b), steepness=0.76, sigma_r=0.52, n_age=44)
cfg <- opal_config(dat, dt=1, catch_method="harvest_rate", biology=bio)
cfg <- suppressMessages(vary(cfg, "selectivity_length","noncommercial", by=by_mirror("commercial")))
cfg <- weights(cfg,"length_composition",distribution="multinomial")
cfg <- form(cfg,"selectivity_length","research",form="double_normal")
