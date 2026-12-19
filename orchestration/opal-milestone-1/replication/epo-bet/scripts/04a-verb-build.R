# #320 epo-bet, step 3 (part a): build the configuration from scratch with opal_data(),
# biology(), opal_config() and the verbs. The observation tables and the SS3 biology
# vectors/selectivity values are read from the legacy import of the stored O2 (step 1);
# the structure (forms, mirrors, likelihood, initial state) is written with the verbs.
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
tmp = Sys.getenv("EPO320_TMP", "/tmp/epo320"); options(width = 220)
p = readRDS(file.path(tmp, "prep.rds")); stored = readRDS(file.path("/home/user/opal-sandbox/case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds"))$O2
imp = suppressMessages(opal_from_legacy(stored$data, list(first_year = 1975, dt = 0.25), stored$fit$parameters, stored$map,
                                        bounds = stored$bounds, random = stored$random, phases = stored$phases))
od = imp$data; ip = imp$parameters
print(table(od$fleets$type)); print(imp$version_map[, ]); 
print(head(ip[ip$quantity == "selectivity", ], 10)); print(unique(ip[ip$quantity == "selectivity", c("quantity", "parameter")]))
print(imp$timing[!duplicated(imp$timing$process), ]); print(unique(imp$timing$fraction))
saveRDS(list(imp = imp), file.path(tmp, "imp.rds"))
