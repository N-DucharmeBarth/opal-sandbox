here <- Sys.getenv("P2_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space")
source(file.path(here, "scripts/model.R")); D <- simulate_data(4000, seed = 1); saveRDS(D, file.path(here, "output/simdata.rds"))
cat("ssb range", range(D$truth$ssb), "mean F", rowMeans(exp(D$truth$logF)), "ncomp", length(D$comp_t), "nI", length(D$obsI), "\n")
cat("T=256: ncomp", sum(D$comp_t <= 256), "nI", sum(D$idx_t <= 256), "\n")
