# opaka: the penalised three-way at the NUTS-RE posterior mean sigma_R (for the sigma-free comparison). Saves output/05c-opaka-mt-s-nuts.rds
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/03-lib.R")
m <- model_inputs("opaka"); sg <- readRDS(file.path(OUT, "05b-opaka-nuts-re.rds"))$Qall[, "sigma_r"] |> mean()
res <- list(); res[[sprintf("s%.3f", sg)]] <- mt_study(m, "opaka", sg); saveRDS(res, file.path(OUT, "05c-opaka-mt-s-nuts.rds")); cat("DONE\n")
