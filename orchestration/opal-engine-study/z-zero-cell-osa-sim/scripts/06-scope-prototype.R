# Prototype check of osa-full-likelihood-scope.patch: with options(opal.skip_zero_cells = TRUE), how many builds inside opal_osa() use the shortcut?
# Z_LIB = patched library (shortcut only) or z-lib-patched2 (patched + scope patch). Counts guard calls that returned TRUE during opal_osa().
source("/home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/00-common.R")
options(opal.skip_zero_cells = TRUE)
o <- readRDS(file.path(CACHE, "opt-DM.rds"))
x <- opal_attach_fit(build_x("DM"), opt = list(par = o$par, objective = o$objective, convergence = 0L, message = "fixed"), check = FALSE)
orig <- get(".opal_skip_zero_cells", asNamespace("opal")); n <- new.env(); n$calls <- 0L; n$true <- 0L
ns <- asNamespace("opal"); unlockBinding(".opal_skip_zero_cells", ns)
assign(".opal_skip_zero_cells", function(obs_i) { r <- orig(obs_i); n$calls <- n$calls + 1L; n$true <- n$true + r; r }, ns)
r <- suppressMessages(opal_osa(x)); res <- opal_derived(r, "osa")$residuals
cat(sprintf("LIB %s: guard calls %d, shortcut taken %d; option after call: %s\n", basename(LIB), n$calls, n$true, getOption("opal.skip_zero_cells")))
saveRDS(list(calls = n$calls, true = n$true, residual = res$residual), file.path(OUT, paste0("06-scope-", basename(LIB), ".rds")))
