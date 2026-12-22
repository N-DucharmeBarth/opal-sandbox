# #320 swpo-alb, step 1: every stored fit (gap table) and the optional annual variant's legacy round trip.
# opal_from_legacy() -> opal_setup() -> opal_obj(), compared with the legacy opal_obj() at the same estimates.
# Run: R --no-init-file -f 01-legacy-roundtrip.R  (after 00-annual-legacy.R)
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
root = "/home/user/opal-sandbox"; rep_dir = file.path(root, "orchestration/opal-milestone-1/replication/swpo-alb")
source(file.path(root, "shared/ss3-to-opal/opal-contract.R"))
tabs = file.path(rep_dir, "tables"); dir.create(tabs, FALSE, TRUE)
dd = file.path(root, "case-studies/swpo-alb/vignettes/data")
# ---- gap table: the 20 stored fits -----------------------------------------------------------------
gaps = rbindlist(list(
  data.table(cache = "opal-fits", fit = c("O1", "O1-mid"), n_season = 4L,
             gap = "seasons within a step (n_season = 4); also fixed selectivity at age (sel_fa_external)",
             owner = "out of scope (user decision 2026-12-18); sel_fa_external: stage 5"),
  data.table(cache = "opal-sel-fits", fit = c("O1i", "O2", "O2-split"), n_season = 4L,
             gap = c("n_season = 4; sel_fa_external", "n_season = 4", "n_season = 4; per-season fisheries"),
             owner = c("out of scope; sel_fa_external: stage 5", "out of scope", "out of scope")),
  data.table(cache = "opal-sel-fits", fit = c("O1q", "O2q"), n_season = 1L,
             gap = c("quarterly steps (dt = 0.25) with annual recruitment; sel_fa_external", "quarterly steps with annual recruitment"),
             owner = c("stage 7 (recruitment(deviations = 'per_year')); sel_fa_external: stage 5", "stage 7")),
  data.table(cache = "age-sel-fits", fit = c("O3", "O3-SD2", "O3-all", "O4", "O4-all"), n_season = 4L,
             gap = "n_season = 4 (age-based or hybrid selectivity)", owner = "out of scope"),
  data.table(cache = "hybrid-fits", fit = c("O4-fix", "O4q", "O4q-fix"), n_season = c(4L, 1L, 1L),
             gap = c("n_season = 4", "quarterly steps with annual recruitment", "quarterly steps with annual recruitment"),
             owner = c("out of scope", "stage 7", "stage 7"))))
cnt = 0L
for (cf in unique(gaps$cache)) { x = readRDS(file.path(dd, sprintf("swpo-alb-%s.rds", cf)))
  fl = if (!is.null(x$fits)) x$fits else x
  gaps[cache == cf, contract := vapply(fit, function(n) { y = fl[[n]]
    tryCatch(if (!is.null(y$model)) { check_opal_contract(y); "v6" } else sprintf("v6 (sandbox cache, opal_sha %s)", substr(x$session$opal_sha, 1, 7)), error = function(e) "not v6") }, "")] }
fwrite(gaps, file.path(tabs, "01-gap-table.csv")); print(gaps[, .(fit, n_season, contract)])
# one quick check of the O1 family's refusal in this opal
f = readRDS(file.path(dd, "swpo-alb-opal-fits.rds"))$O1
ref = tryCatch({opal_from_legacy(f$data, list(first_year = 1954, dt = 1), f$fit$parameters, f$map, f$bounds, f$random, f$phases); "imported"},
               error = function(e) conditionMessage(e))
writeLines(c("O1 (n_season = 4):", ref), file.path(tabs, "01-O1-import-message.txt")); print(ref)
# ---- optional annual variant ---------------------------------------------------------------------
a = readRDS(file.path(rep_dir, "cache/alb-annual-legacy.rds")); d = a$data; P = a$legacy_fit$parameters; mp = a$map; bd = a$bounds
msgs = character()
res = withCallingHandlers({
  cfg = opal_from_legacy(d, list(first_year = 1954, dt = 1, year_start_month = 10), P, mp, bounds = bd, random = character(), phases = NULL)
  setup = opal_setup(cfg); ao = opal_obj(setup); lo = opal_obj(d, P, mp, bounds = bd, random = character())
  nw = opal_rtmb(opal_build(ao), fresh = TRUE); lg = opal_rtmb(opal_build(lo), fresh = TRUE)
  p = lg$par; gl = lg$gr(p); gn = nw$gr(nw$par)
  data.table(fit = "O2-annual (not stored)", data_identical = identical(ao$data, d), params_identical = identical(ao$parameters, P),
    map_identical = identical(ao$map, mp), par_identical = isTRUE(all.equal(unname(p), unname(nw$par), tolerance = 0)),
    obj_legacy = lg$fn(p), obj_new = nw$fn(nw$par), obj_diff = nw$fn(nw$par) - lg$fn(p), gr_maxdiff = max(abs(gl - gn)), gr_max = max(abs(gn)),
    data_neq = paste(Filter(function(k) !identical(ao$data[[k]], d[[k]]), intersect(names(d), names(ao$data))), collapse = ","),
    data_only_legacy = paste(setdiff(names(d), names(ao$data)), collapse = ","), data_only_new = paste(setdiff(names(ao$data), names(d)), collapse = ","))
}, message = function(m) { msgs <<- c(msgs, trimws(conditionMessage(m))); invokeRestart("muffleMessage") })
res$messages = paste(unique(msgs), collapse = " | "); fwrite(res, file.path(tabs, "01-legacy-roundtrip-annual.csv")); print(t(res))
saveRDS(list(cfg = cfg, setup = setup), file.path(rep_dir, "cache/alb-annual-import.rds"))
