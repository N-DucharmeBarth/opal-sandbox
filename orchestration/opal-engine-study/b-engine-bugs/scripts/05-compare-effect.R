# Compare 04-effect-lib-dev.csv (current dev 8ee5dd9) with 04-effect-lib-fix.csv (the fix): objective change at each stored optimum.
O <- "/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/output"
d <- read.csv(file.path(O, "04-effect-lib-dev.csv")); f <- read.csv(file.path(O, "04-effect-lib-fix.csv"))
m <- merge(d, f, by = "model", suffixes = c("_dev", "_fix"), sort = FALSE)
m$diff <- m$joint_objective_fix - m$joint_objective_dev
out <- m[, c("model", "stored_objective_dev", "joint_objective_dev", "joint_objective_fix", "diff", "max_hrate_dev", "max_hrate_fix", "max_sumF_dev",
             "min_1_minus_sumF_dev", "n_neg_numbers_dev", "lp_penalty_dev", "n_random_dev")]
options(width = 200); print(out, digits = 10, row.names = FALSE); write.csv(out, file.path(O, "05-effect-comparison.csv"), row.names = FALSE)
cat("max |diff|:", max(abs(out$diff), na.rm = TRUE), "\n")
