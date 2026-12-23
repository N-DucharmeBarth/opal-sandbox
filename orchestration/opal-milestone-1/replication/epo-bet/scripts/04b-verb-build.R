# #320 epo-bet, step 3: verb-built configuration, objective at the stored O2 estimates.
# Run after 02a (needs $EPO320_TMP/imp.rds from 04a). R --no-init-file -f 04b-verb-build.R
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
suppressPackageStartupMessages({library(opal); library(data.table)})
tmp = Sys.getenv("EPO320_TMP", "/tmp/epo320"); options(width = 220)
tabs = "/home/user/opal-sandbox/orchestration/opal-milestone-1/replication/epo-bet/tables"
imp = readRDS(file.path(tmp, "imp.rds"))$imp; od = imp$data; ip = imp$parameters; il = imp$likelihood
stored = readRDS("/home/user/opal-sandbox/case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds")$O2
msgs = character()
catch_msgs = function(expr) withCallingHandlers(expr, message = function(m) { msgs <<- c(msgs, trimws(conditionMessage(m))); invokeRestart("muffleMessage") })
vec = function(q) { r = ip[ip$quantity == q, ]; r[order(r$index), "init"] }
gv = function(par) ip[ip$parameter == par, "init"]

# ---- observations (tables from the import of the stored data; fleets are all "fishery") ----
obs = catch_msgs(opal_data(fleets = od$fleets[, c("fleet", "type")], catch = od$catch[, c("fleet", "year", "month", "value", "units")],
                           indices = od$indices[, c("index", "fleet", "year", "month", "value", "sd_log", "units")],
                           compositions = od$compositions[, c("fleet", "type", "year", "month", "bin_lower", "bin_upper", "count")]))
# ---- biology: SS3's cessation growth (SD-linear), vectors at age ----
bio = biology(natural_mortality = vec("natural_mortality"),
              growth = c(L1 = gv("growth_L1"), L2 = gv("growth_L2"), k = gv("growth_k"), A1 = 0.5, A2 = 10),
              growth_cv = c(gv("growth_cv_1"), gv("growth_cv_2")), growth_form = "cessation", growth_variability = "sd",
              maturity = vec("maturity"), fecundity = vec("fecundity"), weight = vec("weight"),
              spawning_potential = vec("spawning_potential"), sex_ratio = vec("sex_ratio"),
              length_weight = c(a = gv("length_weight_a"), b = gv("length_weight_b")), steepness = 1, sigma_r = 0.6)
cfg = catch_msgs(opal_config(obs, dt = 0.25, catch_method = "harvest_rate", biology = bio, length_bins = c(start = 20, width = 2, count = 90)))
print(cfg)

# ---- likelihood: SS3's multinomial (lambda 1, variance adjustment per fleet, add-to-comp 1e-5), priors off ----
lc = il[il$component == "length_composition", ]
cfg = weights(cfg, "length_composition", target = lc$target, distribution = "multinomial", lambda = 1, add_to_comp = 1e-5)
cfg = weights(cfg, "length_composition", var_adjust = setNames(lc$var_adjust, lc$target))
cfg = weights(cfg, "prior", lambda = 0)
# ---- timing: catch, index, compositions at the start of the step, spawning at its end (as the import) ----
cfg = timing(cfg, "catch", fraction = 0); cfg = timing(cfg, "index", fraction = 0)
cfg = timing(cfg, "composition", fraction = 0); cfg = timing(cfg, "spawning", fraction = 1)
# ---- selectivity: double normals; fleet_20 (OBJ-Disc) age-based; shared parameters as the stored map ----
lenf = setdiff(od$fleets$fleet, "fleet_20")
cfg = form(cfg, "selectivity_length", lenf, form = "double_normal")
cfg = form(cfg, "selectivity_age", "fleet_20", form = "double_normal")
mirrors = list(fleet_02 = "fleet_09", fleet_03 = "fleet_10", fleet_04 = "fleet_11", fleet_05 = "fleet_12", fleet_06 = "fleet_13",
               fleet_07 = "fleet_14", fleet_15 = "fleet_21", fleet_19 = "fleet_22")
for (src in names(mirrors)) cfg = vary(cfg, "selectivity_length", mirrors[[src]], by = by_mirror(src))
# ---- initial state: equilibrium with initial F and age deviations (stored: 25 of 41 deviations estimated) ----
initf = ip[ip$quantity == "initial_state" & ip$parameter == "initial_f", ]
fl = setNames(initf$init, initf$target)
cfg = initial_state(cfg, initial_f = fl, deviations = TRUE)
msgs0 = msgs
vp = cfg$parameters
key = function(d) paste(d$quantity, d$parameter, ifelse(is.na(d$version), "", d$version), ifelse(is.na(d$target), "", d$target), ifelse(is.na(d$index), 0, d$index), sep = "|")
vp$key = key(vp); ip$key = key(ip)
cat("rows in verb build not in import:\n"); print(vp[!vp$key %in% ip$key, c("quantity", "parameter", "version", "target", "index")])
cat("rows in import not in verb build (n):", sum(!ip$key %in% vp$key), "\n"); print(table(ip$quantity[!ip$key %in% vp$key]))
saveRDS(list(cfg = cfg, ip = ip, vp = vp), file.path(tmp, "verb-cfg-structure.rds"))

# ---- table edit: copy the stored O2 values (init, bounds, estimate flag) into the verb-built table by key ----
SHIFT = as.numeric(Sys.getenv("EPO_T50_SHIFT", "0"))
AGE_SHIFT = as.numeric(Sys.getenv("EPO_AGE_SHIFT", "0.25"))
copy_values = function(cfg, shift = SHIFT, age_shift = AGE_SHIFT) {
  vp = cfg$parameters; vp$key = key(vp); m = match(vp$key, ip$key); ok = !is.na(m)
  for (col in c("init", "lower", "upper", "estimate", "transform")) vp[[col]][ok] = ip[[col]][m[ok]]
  g = vp$parameter == "growth_t50"; vp$init[g] = vp$init[g] + shift
  # an age-based selectivity peak is in years: the first age class is age dt here (age 0 in the stored fit)
  a = vp$quantity == "selectivity_age" & vp$index == 1 & vp$estimate %in% FALSE; vp$init[a] = vp$init[a] + age_shift
  a = vp$quantity == "selectivity_age" & vp$index == 1 & vp$estimate %in% TRUE; vp$init[a] = vp$init[a] + age_shift
  # growth_age_offset (-0.25): the stored model's first age class is age 0, here it is age dt; a table row the verbs do not write
  if (!"growth_age_offset" %in% vp$parameter) { r = ip[ip$parameter == "growth_age_offset", ]; r$key = key(r); vp = rbind(vp, r[, names(vp)]) }
  cfg$parameters = vp[, setdiff(names(vp), "key")]; cfg
}
leg = opal_obj(stored$data, stored$fit$parameters, stored$map, bounds = stored$bounds, random = stored$random)
lo = opal_rtmb(opal_build(leg), fresh = TRUE); obj_leg = lo$fn(lo$par)
try_one = function(cfg, label) {
  m = character(); res = tryCatch(withCallingHandlers({
    st = opal_setup(cfg); o = opal_rtmb(opal_build(opal_obj(st)), fresh = TRUE)
    c(objective = o$fn(o$par), n_par = length(o$par), max_gradient = max(abs(o$gr(o$par))))
  }, message = function(x) { m <<- c(m, trimws(conditionMessage(x))); invokeRestart("muffleMessage") }),
  error = function(e) { cat(label, "ERROR:", conditionMessage(e), "\n"); NULL })
  if (!is.null(res)) cat(label, "objective", format(res[["objective"]], digits = 12), "legacy", format(obj_leg, digits = 12),
                         "diff", res[["objective"]] - obj_leg, "n_par", res[["n_par"]], "\n"); cat(m, sep = "\n"); res
}
print(cfg$likelihood[, 1:8])
cfg1 = copy_values(cfg); r1 = try_one(cfg1, "copied values, growth_age_offset row added")

# ---- where do the data and parameters differ from the stored fit? ----
st1 = suppressMessages(opal_setup(cfg1)); ao = opal_obj(st1)
cmpk = function(a, b) Filter(function(k) !isTRUE(all.equal(a[[k]], b[[k]], tolerance = 1e-9)), intersect(names(a), names(b)))
dk = cmpk(ao$data, stored$data); cat("data fields differing:", paste(dk, collapse = ", "), "\n")
for (k in dk) { a = ao$data[[k]]; b = stored$data[[k]]
  if (is.numeric(a) && length(a) == length(b)) cat(k, ": max abs diff", max(abs(a - b)), " (n differing", sum(abs(a - b) > 1e-9), "of", length(a), ")\n") else cat(k, ": lengths", length(a), length(b), "\n") }
pk = cmpk(ao$parameters, stored$fit$parameters); cat("parameters differing:", paste(pk, collapse = ", "), "\n")
for (k in pk) { a = ao$parameters[[k]]; b = stored$fit$parameters[[k]]; cat(k, ": max abs diff", max(abs(a - b)), "\n") }
cat("map differing:", paste(cmpk(ao$map, stored$map), collapse = ", "), "\n")
saveRDS(list(cfg1 = cfg1, obj_leg = obj_leg), file.path(tmp, "verb-cfg1.rds"))

# ---- gradient at the stored estimates and the table of results ----
no = opal_rtmb(opal_build(ao), fresh = TRUE)
same_names = identical(names(no$par), names(lo$par)); # the shared selectivity parameters are numbered in a different order, so compare the sorted vectors
pd = max(abs(sort(no$par) - sort(lo$par)))
gd = max(abs(sort(no$gr(no$par)) - sort(lo$gr(lo$par))))
cat("parameter names identical:", same_names, " max |par diff|:", pd, " max |gradient diff|:", gd, "\n")
res = data.table(item = c("objective, verb-built", "objective, legacy", "difference", "n estimated parameters (verb / legacy)", "max |parameter difference| (sorted vectors)",
                          "max |gradient difference| (sorted; max gradient)"),
                 value = c(format(r1[["objective"]], digits = 12), format(obj_leg, digits = 12), format(r1[["objective"]] - obj_leg, digits = 3),
                           paste(length(no$par), length(lo$par), sep = " / "), format(pd, digits = 3), sprintf("%s (%s)", format(gd, digits = 3), format(max(abs(lo$gr(lo$par))), digits = 3))))
fwrite(res, file.path(tabs, "04-verb-vs-legacy-at-stored.csv")); print(res)
fwrite(data.table(message = msgs), file.path(tabs, "04-verb-build-messages.csv"))
