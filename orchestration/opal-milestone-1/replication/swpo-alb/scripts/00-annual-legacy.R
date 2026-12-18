# #320 swpo-alb, optional annual variant (NOT a stored fit): the sandbox's O2 rebuilt with
# n_season = 1 (annual steps, the year's catch removed at the start of the October-September
# year, as the handover review's verb build does), through the sandbox converter and helpers.
# Writes cache/alb-annual-legacy.rds: legacy data, start, map, bounds and the legacy fit.
# Run: R --no-init-file -f 00-annual-legacy.R  (about 5 min)
.libPaths(c(Sys.getenv("OPAL_LIB", "/home/user/rlib"), .libPaths()))
root = "/home/user/opal-sandbox"; sc = file.path(root, "case-studies/swpo-alb/scripts")
cache = file.path(root, "orchestration/opal-milestone-1/replication/swpo-alb/cache"); dir.create(cache, FALSE, TRUE)
# the sandbox set-up without the seasonal replays: n_season = 1
L = readLines(file.path(sc, "swpo-alb-opal-setup.r"))
rp = grep("^# Replays", L); gm = grep("^# MFCL's length-at-age through the year", L)
L = c(L[1:(rp - 2)], L[(gm - 1):length(L)])
L = sub("index_fisheries = 14:15, sigma_r = sigma_r)", "index_fisheries = 14:15, sigma_r = sigma_r, n_season = 1L)", L, fixed = TRUE)
eval(parse(text = L), envir = globalenv())
saved = list()
eval(parse(text = readLines(file.path(sc, "swpo-alb-fit-helpers.r"))), envir = globalenv())
stopifnot(d0$n_season == 1L)
# O2 as 05-fit-opal-selectivity.r: annual ages, mid-year growth, own length-based selectivity
d2 = d0; d2$lambdas = init_lambdas(d0$lambdas); d2$sel_fa_external = NULL
d2$sel_type_f = sel_type_f; d2$sel_basis_f = rep(1L, d2$n_fishery)
p2 = annual_start(p0)
# the scale of the annual model is weakly determined (handover review): MFCL-matched log_B0 runs to the bound
# from here, so start at the handover build's B0 (about 5e5)
cat('MFCL-matched log_B0:', p2$log_B0, '\n'); p2$log_B0 = log(5e5)
pla_a = pla_of(d2, p2)
for (cg in unique(group_f)) { f = which(group_f == cg)
  sd_ = seed_curve(sel_type_f[f[1]], cv$selectivity$sel_fa_external[f, , drop = FALSE], pla_a, d2$len_mid)
  p2$par_sel[f, ] = matrix(sd_$par, length(f), 6, byrow = TRUE) }
m2 = a_map(p2, sel_map(group_f, sel_type_f))
# From the sandbox's own start (MFCL-matched initial population, seeds fitted to MFCL's selectivity) the annual model
# runs to the log_B0 bound (objective 6700+, B0 3.6e9; see report): the scale is weakly determined (handover review).
# So the start is the handover build's fit (03b-verb-build.R, same 106 estimated parameters in the same engine
# layout), evaluated with the sandbox's own legacy data and optimised by the sandbox's fit_model().
hf = readRDS(file.path(cache, "swpo-alb-fit-dt1.rds")); ps = hf$fit$parameters[names(p2)]
stopifnot(identical(names(ps), names(p2)), all(lengths(ps) == lengths(p2)))
for (k in names(ps)) attributes(ps[[k]]) = attributes(p2[[k]])
saved = list(); fit2 = fit_model(d2, ps, m2, "O2-annual")
# bounds as fit_model() uses them, named like opal's stored bounds ("par[i]")
ob = MakeADFun(cmb(opal_model, d2), ps, map = m2, silent = TRUE); nm = names(ob$par)
lower = ifelse(nm == "log_B0", 0, ifelse(nm == "par_sel", -7, ifelse(nm == "log_cpue_q", -15, -10)))
upper = ifelse(nm == "log_B0", 22, ifelse(nm == "par_sel", 7, ifelse(nm == "log_cpue_q", 15, 10)))
sc_ = attr(m2$par_sel, "col"); i = which(nm == "par_sel")
lower[i] = c(-2, -7, -6, -6, -10, -8)[sc_]; upper[i] = c(2, 7, 3, 3, 10, 8)[sc_]
nn = ave(seq_along(nm), nm, FUN = seq_along); nn = ifelse(nm == "log_B0", "log_B0", sprintf("%s[%d]", nm, nn))
names(lower) = names(upper) = nn
saveRDS(list(data = d2, start = ps, map = m2, bounds = list(lower = lower, upper = upper), legacy_fit = fit2,
             parameters = fit2$parameters, session = session_record(), group_f = group_f, sel_type_f = sel_type_f),
        file.path(cache, "alb-annual-legacy.rds"))
cat(sprintf("O2-annual legacy: objective %.3f max gradient %.3g n_par %d at bounds %d\n", fit2$objective, fit2$max_gradient, fit2$n_par, fit2$at_bound))
