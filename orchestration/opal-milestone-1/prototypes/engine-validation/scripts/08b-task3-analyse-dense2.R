source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/00-common.R")
S <- readRDS(file.path(OUT, "t3-mcmc-dense2.rds")); m <- model_inputs("io-yft"); map <- m$map; mm <- matrix(as.integer(as.character(map$par_sel)), nrow(m$parameters$par_sel)); mm[14:15, ] <- NA; mm[c(1,2,3,10,12), 2] <- NA; map$par_sel <- factor(mm)
obj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = map, silent = TRUE); nm <- opal:::.opal_expand_parameter_names(names(obj$par))
mon <- S$monitor; mon$name <- c(nm, rep(NA, nrow(mon) - length(nm)))[as.integer(mon$variable)]
cat("chains", S$chains, " warm", S$warm, " draws", S$ndraw, " wall s", S$sec, "\n"); cat("divergent per chain", S$divergent, " rate", S$div_rate, "\n"); cat("leapfrog", S$leap, " step", S$step, " depth", S$depth, "\n")
cat("max rhat", S$rhat_max, " min bulk", S$ess_bulk_min, " min tail", S$ess_tail_min, " n rhat>1.01:", S$n_rhat_gt_1.01, "\n")
print(head(mon[order(mon$ess_bulk), c("variable", "name", "rhat", "ess_bulk", "ess_tail")], 8)); print(head(mon[order(-mon$rhat), c("name", "rhat", "ess_bulk", "ess_tail")], 5))
d <- readRDS("/home/user/work/s/t3-draws-dense2.rds"); cat("draws dim:", dim(d), " dimnames3:", head(dimnames(d)[[3]], 3), "...", tail(dimnames(d)[[3]], 2), "\n")
d <- d[(S$warm + 1):dim(d)[1], , , drop = FALSE]; dm <- matrix(d, prod(dim(d)[1:2]), dim(d)[3]); dm <- dm[, seq_along(nm), drop = FALSE]; lo <- S$lower; up <- S$upper
out <- sweep(dm, 2, lo, "<") | sweep(dm, 2, up, ">"); cat("draws with any parameter outside its opal bound:", sum(rowSums(out) > 0), "of", nrow(dm), "(", round(100 * mean(rowSums(out) > 0), 1), "%)\n")
i <- which(colSums(out) > 0); print(data.frame(name = nm[i], n_outside = colSums(out)[i], lo = lo[i], up = up[i]))
cat("n params ESS_bulk < 400:", sum(mon$ess_bulk < 400, na.rm = TRUE), " tail<400", sum(mon$ess_tail < 400, na.rm = TRUE), "\n")
# key quantities: log_B0, log_R? 
print(mon[mon$name %in% c("log_B0", "log_cpue_q"), c("name", "rhat", "ess_bulk", "ess_tail")])
