# Task 3 (opaka): penalised fits with own ramp, b=1, Methot-Taylor, SS3 ramp at sigma_R 0.52 (the model's) and at the Laplace estimate. Saves output/05a-opaka-mt.rds
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/03-lib.R")
m <- model_inputs("opaka"); lap <- readRDS(file.path(OUT, "02-opaka-full.rds")); sgl <- lap$qty[["sigma_r"]]
res <- list(); for (sg in c(0.52, sgl)) res[[sprintf("s%.3f", sg)]] <- mt_study(m, "opaka", sg)
saveRDS(res, file.path(OUT, "05a-opaka-mt.rds")); cat("DONE\n")
