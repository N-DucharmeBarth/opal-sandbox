# Handover review, part 1. SWPO albacore M3 (region 1): run the sandbox MFCL
# converter once and keep what a user would have: observations in calendar
# time, biology at age and MFCL's growth. Script 11 builds the model from it.
.libPaths(c("/opt/opal-dev-lib", .libPaths()))
suppressPackageStartupMessages({library(data.table); library(magrittr); library(opal); library(RTMB)})
proj_dir = "/home/user/opal-sandbox"; out_dir = Sys.getenv("HR_OUT", "/tmp/hr")
dir_m3 = file.path(proj_dir, "case-studies/swpo-alb/model-files/mfcl/03-fixed-growth")
source(file.path(proj_dir, "shared/extractors/mfcl/parse-frq.r"))
for (f in list.files(file.path(proj_dir, "shared/mfcl-to-opal"), "\\.R$", full.names = TRUE)) source(f)
sigma_r = sqrt(log(1 + 0.71^2))
cv = mfcl_to_opal(dir_m3, "alb.frq", "03.par", "plot-03.par.rep", index_fisheries = 14:15, sigma_r = sigma_r)
d = cv$data; mf = cv$mfcl
str(cv, max.level = 1); str(cv$meta, max.level = 1); str(mf, max.level = 1)
print(head(mf$incidents)); print(head(cv$lf)); print(head(cv$lf_season)); print(head(as.data.table(d$cpue_data)))
print(unlist(d[c("n_year","n_season","n_age","n_len","n_fishery","first_yr","last_yr","len_bin_start","len_bin_width","min_age","A1","A2")]))
lfit = mfcl_read_length_fit(file.path(dir_m3, "length.fit")); laa_month = mfcl_length_at_age_by_month(lfit)
saveRDS(list(cv = cv, laa_month = laa_month, sigma_r = sigma_r), file.path(out_dir, "swpo-alb-cv.rds"))
