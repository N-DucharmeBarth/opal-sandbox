# Handover review, part 1. SWPO albacore M3 (region 1): run the sandbox MFCL
# converter once and keep what a user would have: observations in calendar
# time, biology at age and MFCL's growth. Script 11 builds the model from it.
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(data.table); library(magrittr); library(opal); library(RTMB)})
proj_dir = "/home/user/opal-sandbox"; out_dir = Sys.getenv("HR_OUT", "/home/user/opal-sandbox/orchestration/opal-milestone-1/replication/swpo-alb/cache")
dir_m3 = file.path(proj_dir, "case-studies/swpo-alb/model-files/mfcl/03-fixed-growth")
source(file.path(proj_dir, "shared/extractors/mfcl/parse-frq.r"))
for (f in list.files(file.path(proj_dir, "shared/mfcl-to-opal"), "\\.R$", full.names = TRUE)) source(f)
sigma_r = sqrt(log(1 + 0.71^2))
cv = mfcl_to_opal(dir_m3, "alb.frq", "03.par", "plot-03.par.rep", index_fisheries = 14:15, sigma_r = sigma_r)
d = cv$data; mf = cv$mfcl

invisible(0)

lfit = mfcl_read_length_fit(file.path(dir_m3, "length.fit")); laa_month = mfcl_length_at_age_by_month(lfit)
saveRDS(list(cv = cv, laa_month = laa_month, sigma_r = sigma_r), file.path(out_dir, "swpo-alb-cv.rds"))
