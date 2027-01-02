# Nicholas Ducharme-Barth
# 2026-12-25
# South Atlantic albacore: the last bridge step (07-age-selectivity) as an opal model, evaluated at
# SS3's estimates and fitted, and compared with SS3.
#
# NOT the ICCAT assessment: a rebuild from the published paper and public ICCAT data (README.md).
# Data: ICCAT (www.iccat.int); assessment: Kikuchi et al. (2026), SCRS/2026/156.
#
# Needs the opal pre-release v0.2.9001 (commit c03ff47a) in a library of its own, because the
# prebuilt R environment has 0.2.0. OPAL_LIB names it (default /opt/opal-0.2.9001):
#   git clone --branch v0.2.9001 https://github.com/N-DucharmeBarth-NOAA/opal <dir>
#   mkdir -p /opt/opal-0.2.9001 && R CMD INSTALL --library=/opt/opal-0.2.9001 <dir>
# Run 02 and 03 first. SATL_ALB_REFIT=true refits.
#
# Models, all with SS3's data, fixed values, bounds and data weights (multinomial, no priors):
#   O0   opal evaluated at SS3's estimates, not fitted
#   O1   fitted
#   O2   O1 without opal's penalty on the sum of the fleets' harvest rates. Takes more fish of
#        some ages than there are
#   O3   O1 with selectivity by length, as in the assessment, and opal's use of it
#   O4   O1 with opal's defaults for the data weights: Dirichlet-multinomial length compositions
#        with the dispersion estimated, sample size = number of fish
#   O1a, O3a   O1 and O3 with SS3's limit in place of opal's: at most 95% of each age, summed
#        over fleets, instead of a sum of the fleets' full harvest rates of at most 1. A test: one
#        line of opal's do_dynamics() is replaced in memory for these fits only
#   O3L, O3La   O3 and O3a with the curve by length kept for the lengths and the weight of the catch, as in
#        SS3, where opal reduces it to one value per age. Also a test in memory
#        (both tests: shared/ss3-to-opal/opal-test-variants.R)

    opal_lib = Sys.getenv("OPAL_LIB", "/opt/opal-0.2.9001")
    .libPaths(c(opal_lib, .libPaths()))
    suppressMessages({
        library(data.table)
        library(r4ss)
        library(opal)
    })
    stopifnot(packageVersion("opal") == "0.2.9001")
    options(opal.quiet = TRUE)

    proj_dir = this.path::this.proj()
    dir_case = file.path(proj_dir, "case-studies", "satl-alb")
    source(file.path(dir_case, "scripts", "ss3-model-functions.r"))
    source(file.path(proj_dir, "shared", "ss3-to-opal", "opal-test-variants.R"))
    refit = identical(Sys.getenv("SATL_ALB_REFIT"), "true")
    years = 1956:2024
    fleets = paste0("fleet_", 1:5)
    index_fleet = c(CTP_LL_TB1 = 1, CTP_LL_TB2 = 1, JPN_LL_TB2 = 2, BRA_URY_LL = 3, ZAF_BB = 4)
    # opal's settings that follow SS3 (used by get_cfg and the vignette)
    half_width = function(p) sqrt(log(2) * exp(p))      # SS3's ln(width) -> cm to half height

#_____________________________________________________________________________
# Read SS3
    ss3 = lapply(c(age = "07-age-selectivity", length = "06-catch-pulse"), function(j)
        SS_output(file.path(dir_ss3, j), covar = FALSE, verbose = FALSE, printstats = FALSE))
    ss3_par = function(r, label) {
        x = r$parameters$Value[r$parameters$Label == label]
        stopifnot(length(x) == 1L)
        x
    }
    ss3_dq = function(r, label) r$derived_quants$Value[r$derived_quants$Label == label]

#_____________________________________________________________________________
# Data: SS3's input, as opal's calendar tables
    len = fread(file.path(dir_ref, "iccat", "length-comps-corrected.csv"))[in_paper == TRUE]
    len[, count := n / sum(n) * round(log(n_fish), 4), by = .(fleet, year)]     # input sample size ln(fish)
    get_data = function(all_fish = FALSE) {                    # all_fish: sample size = number of fish
        opal_data(
            catch = catch[, .(fleet = fleets[fleet], year, value = catch_t, units = "t")],
            indices = index[, .(index = index_fleet_name(fleet), fleet = index_fleet_name(fleet), year, month = 1L, value,
                                sd_log = round(sqrt(log(1 + cv_used^2)), 5),
                                units = fifelse(fleet == 10, "t", "numbers"))],
            compositions = len[, .(fleet = fleets[fleet], type = "length", year, bin_lower = length_bin,
                                   bin_upper = length_bin + 5, count = if (all_fish) n / sum(n) * n_fish else count,
                                   bin_units = "cm"), by = .(f = fleet, y = year)][, !c("f", "y")])
    }
    index_fleet_name = function(f) names(index_fleet)[match(f, 6:10)]

# Biology: SS3's values at the start of the year (natural mortality of the long season, in which
# the year's mortality takes place)
    get_biology = function(r) {
        eg = as.data.table(r$endgrowth)
        k = 0.238; linf = 121.24
        l0 = ss3_par(r, "L_at_Amin_Fem_GP_1")
        biology(natural_mortality = eg[Seas == 2, M],
                growth = c(L1 = l0, L2 = linf + (l0 - linf) * exp(-15 * k), k = k, A1 = 1, A2 = 16),   # opal's age 1 is SS3's age 0
                growth_cv = 0.125, maturity = c(rep(0, 5), 0.5, rep(1, 10)),
                length_weight = c(a = 1.3718e-5, b = 3.0973), steepness = 0.75, sigma_r = 0.4,
                weight = eg[Seas == 1, Wt_Beg], spawning_potential = eg[Seas == 1, `Mat*Fecund`], n_age = 16)
    }

#_____________________________________________________________________________
# Configuration: SS3's structure with the parameter values of the SS3 run r
    get_cfg = function(r, by = "age", all_fish = FALSE) {
        cfg = opal_config(get_data(all_fish), dt = 1, catch_method = "harvest_rate", biology = get_biology(r),
                          first_year = 1956, last_year = 2024, length_bins = c(start = 15, width = 5, count = 30))
        cfg = weights(cfg, "length_composition", distribution = "multinomial")
        cfg = weights(cfg, "length_composition",                       # opal divides by var_adjust, SS3 multiplies
                      var_adjust = setNames(1 / francis$weight, fleets[francis$fleet]))
        # selectivity: double normal (fleets 1-4), logistic (5); indices mirror their fleet
        sel = paste0("selectivity_", by)
        cfg = form(cfg, sel, fleets[1:4], form = "double_normal")
        if (by == "age") cfg = form(cfg, sel, fleets[5], form = "logistic")
        for (i in names(index_fleet)) cfg = vary(cfg, sel, i, by = by_mirror(fleets[index_fleet[[i]]]))
        for (p in c("B0", "selectivity", "catchability", "growth_L1", "growth_L2", "growth_k", "growth_cv_1", "growth_cv_2"))
            cfg = priors(cfg, p, prior = "none")
        # SS3's estimates and bounds; opal counts ages from 1, SS3 from 0
        shift = if (by == "age") 1 else 0
        lab = if (by == "age") "Age" else "Size"
        lo = if (by == "age") c(0.5, -12, -1, -1, -15.1, -9) else c(30, -12, -2, -2, -15.1, -9)
        up = if (by == "age") c(14, 4, 6, 6, 5, 9) else c(140, 4, 9, 9, 5, 9)
        natural = function(p) c(p[1] + shift, plogis(p[2]), half_width(p[3]), half_width(p[4]), plogis(p[5]), plogis(p[6]))
        slots = c("peak", "plateau_fraction", "ascending_width", "descending_width", "start", "end")
        fixed = if (by == "age") c("plateau_fraction", "start") else "start"
        for (f in 1:4) {
            p = sapply(c("peak", "top_logit", "ascend_se", "descend_se", "start_logit", "end_logit"),
                       function(k) ss3_par(r, sprintf("%s_DblN_%s_Fleet_0%d(%d)", lab, k, f, f)))
            for (i in 1:6) cfg = parameter_values(cfg, "selectivity", version = fleets[f], slot = slots[i], init = natural(p)[[i]],
                                                  lower = natural(lo)[i], upper = natural(up)[i], estimate = !slots[i] %in% fixed)
        }
        cfg = parameter_values(cfg, "selectivity", version = fleets[5], index = 1,
                               init = ss3_par(r, paste0(lab, "_inflection_Fleet_05(5)")) + shift,
                               lower = if (by == "age") 1.5 else 60, upper = if (by == "age") 15 else 150)
        cfg = parameter_values(cfg, "selectivity", version = fleets[5], index = 2,
                               init = ss3_par(r, paste0(lab, "_95%width_Fleet_05(5)")),
                               lower = if (by == "age") 0.1 else 1, upper = if (by == "age") 12 else 60)
        cfg = parameter_values(cfg, "B0", init = ss3_dq(r, "SSB_Virgin"))
        # deviations: SS3's 1960-2024, none in 1957-59 and 2025; SS3's bias adjustment by year
        rec = as.data.table(r$recruit)[Yr %in% (years + 1)]
        est = rec$Yr %in% 1960:2024
        cfg = parameter_values(cfg, "recruitment_deviation", init = fifelse(est, rec$dev, 0), estimate = est)
        cfg = parameter_values(cfg, "recruitment_bias_adjustment", init = fifelse(est, rec$biasadjuster, 0))
        cfg = initial_state(cfg, initial_f = setNames(c(0, ss3_par(r, "InitF_seas_1_flt_2Fleet_02"), 0, 0, 0), fleets))
        # catchability: SS3 solves it analytically, opal estimates it. Start: SS3's value on opal's scale
        # (opal divides the prediction by its mean over the index years)
        q = as.data.table(r$cpue)[Use == 1, .(q = mean(Exp)), by = Fleet]
        for (f in 6:10) cfg = parameter_values(cfg, "catchability", version = index_fleet_name(f), init = q[Fleet == f, q])
        cfg
    }

    cfgs = list()
    cfgs[["O1"]] = get_cfg(ss3$age)
    cfgs[["O2"]] = weights(cfgs[["O1"]], "penalty", lambda = 0)
    cfgs[["O3"]] = get_cfg(ss3$length, by = "length")
    cfgs[["O4"]] = weights(get_cfg(ss3$age, all_fish = TRUE), "length_composition",
                           distribution = "dirichlet_multinomial", var_adjust = 1)
    cfgs[["O1a"]] = cfgs[["O1"]]
    cfgs[["O3a"]] = cfgs[["O3"]]
    cfgs[["O3L"]] = cfgs[["O3"]]
    cfgs[["O3La"]] = cfgs[["O3"]]
    variant = function(j) {                                    # in the forked process of a fit
        if (grepl("a$", j)) opal_limit_by_age()
        if (grepl("L", j)) opal_keep_length_curve(function(l) 1.3718e-5 * l^3.0973)
    }

#_____________________________________________________________________________
# Evaluate at the starting values (no fit)
    get_report = function(cfg, b0 = NULL) {
        # opal stops when a model's starting value is not finite, so it is built with a large B0
        # and evaluated at the real one
        target = b0 %||% as.data.table(cfg$parameters)[parameter == "B0", init]
        ob = opal_build(opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1e6, upper = 1e8))))
        obj = opal_rtmb(ob)
        p = obj$par
        p[["log_B0"]] = log(target)
        list(nll = as.numeric(obj$fn(p)), report = obj$report(p), gradient = as.numeric(obj$gr(p)))
    }
    o0 = get_report(cfgs[["O1"]])
    # the same at SS3's estimates of step 06, with selectivity by length: opal as it is, and with the curve kept
    o0_by_length = parallel::mclapply(c(O0_length = "O3", O0_length_kept = "O3L"), function(j) {variant(j); get_report(cfgs[[j]])},
                                      mc.cores = 2L, mc.preschedule = FALSE)

#_____________________________________________________________________________
# Fit
    dir_fits = file.path(dir_case, "model-files", "opal")
    dir.create(dir_fits, recursive = TRUE, showWarnings = FALSE)
    # Fitted from SS3's estimates with B0 at 1, 1.15 and 1.4 times SS3's; the best is kept.
    # Standard errors: from the Hessian of the parameters the data determine. Held where they are:
    # parameters on a bound, and those that carry a direction without curvature (e.g. a plateau)
    fit_start = function(cfg, factor) {
        b0 = as.data.table(cfg$parameters)[parameter == "B0", init]
        fit = opal_fit(opal_build(opal_obj(opal_setup(parameter_values(cfg, "B0", init = b0 * factor)))), newton_steps = 3,
                       control = list(eval.max = 5000, iter.max = 5000))
        obj = opal_rtmb(fit)
        p = obj$env$last.par.best
        list(fit = fit, par = p, nll = as.numeric(obj$fn(p)))
    }
    fit_one = function(j) {
        f = file.path(dir_fits, paste0("satl-alb-", tolower(j), "-fit.rds"))
        if (!refit && file.exists(f)) return(readRDS(f))
        t0 = proc.time()[["elapsed"]]
        variant(j)
        factors = c(1, 1.15, 1.4)
        runs = lapply(factors, function(k) tryCatch(suppressWarnings(fit_start(cfgs[[j]], k)), error = function(e) conditionMessage(e)))
        ok = vapply(runs, is.list, NA)
        starts = data.table(model = j, b0_factor = factors, nll = vapply(runs, function(x) if (is.list(x)) x$nll else NA_real_, 0),
                            b0 = vapply(runs, function(x) if (is.list(x)) exp(x$par[["log_B0"]]) else NA_real_, 0),
                            error = vapply(runs, function(x) if (is.list(x)) "" else substr(x, 1, 60), ""))
        if (!any(ok)) stop(j, ": no start gives a fit\n", runs[[1]])
        best = runs[[which.min(starts$nll)]]
        obj = opal_rtmb(best$fit)
        p = best$par
        b = best$fit$bounds
        on_bound = unname(p < b$lower + 1e-4 | p > b$upper - 1e-4)
        g = as.numeric(obj$gr(p))
        h = obj$he(p)
        held = on_bound
        repeat {
            e = eigen(h[!held, !held], symmetric = TRUE)
            if (min(e$values) > 1e-3) break
            held[which(!held)[which.max(abs(e$vectors[, sum(!held)]))]] = TRUE
        }
        stopifnot(!held[names(b$lower) == "log_B0"], !held[grepl("^rdev", names(b$lower))])
        sdr = summary(RTMB::sdreport(obj, par.fixed = p, hessian.fixed = h + diag(1e12 * held)))
        out = list(model = j, fit = best$fit, starts = starts, nll = best$nll, gradient = max(abs(g[!on_bound])),
                   par = data.table(parameter = names(b$lower), estimate = unname(p), se = fifelse(held, NA_real_, sdr[seq_along(p), 2]),
                                    on_bound = on_bound, held = held, gradient = g),
                   ssb_se = sdr[rownames(sdr) == "spawning_biomass_y", 2], report = obj$report(p),
                   minutes = (proc.time()[["elapsed"]] - t0) / 60,
                   opal = as.character(packageVersion("opal")), opal_commit = "c03ff47a109009b771a168ae29404e748e3eca35")
        saveRDS(out, f)
        out
    }
    fits = parallel::mclapply(setNames(nm = names(cfgs)), function(j) try(fit_one(j)), mc.cores = cores, mc.preschedule = FALSE)
    bad = vapply(fits, inherits, NA, "try-error")
    if (any(bad)) stop(paste(names(fits)[bad], unlist(fits[bad]), collapse = "\n"))
    print(rbindlist(lapply(fits, `[[`, "starts")))

#_____________________________________________________________________________
# Results for the vignette
    # full harvest rates (at selectivity 1) by year and fleet
    full_rate = function(rp) sapply(1:5, function(f) {
        k = which.max(rp$sel_fya[f, 1, ])
        rp$hrate_ysfa[, 1, f, k] / rp$sel_fya[f, 1, k]
    })
    max_age_taken = function(rp) apply(apply(rp$hrate_ysfa[, 1, , ], c(1, 3), sum), 1, max)
    # MSY for the fleets' shares of the harvest rate in 2024, as in SS3. opal_msy() refuses O1 and O3,
    # because their harvest penalty is not 0 (the fit is at the limit), so its equations are used here
    msy = rbindlist(lapply(c(O0 = "O0", O1 = "O1", O3 = "O3", O4 = "O4", O1a = "O1a", O3a = "O3a"), function(j) {
        rp = if (j == "O0") o0$report else fits[[j]]$report
        w = full_rate(rp)[69, ]; w = w / sum(w)
        eq = function(u) opal:::.opal_equilibrium(u, w, rp$sel_fya[1:5, 69, ], rp$weight_fya_mod[1:5, 69, ], rp$M_a,
                                                  rp$spawning_potential_a, rp$alpha, rp$beta, 1)
        u = optimise(function(u) -eq(u)$yield, c(0, 1), tol = 1e-9)$minimum
        data.table(model = j, msy = eq(u)$yield, ssb_msy = eq(u)$spawning, u_msy = u)
    }))
    reports = c(list(O0 = o0$report), lapply(fits, `[[`, "report"))
    summary_opal = rbindlist(lapply(names(reports), function(j) {
        rp = reports[[j]]; f = if (j == "O0") NULL else fits[[j]]
        data.table(model = j, nll = if (is.null(f)) o0$nll else f$nll, gradient = f$gradient %||% NA,
                   on_bound = if (is.null(f)) NA else sum(f$par$on_bound), no_curvature = if (is.null(f)) NA else sum(f$par$held & !f$par$on_bound), length = sum(rp$lp_lf_w), survey = sum(rp$lp_cpue_w),
                   recruitment = sum(rp$lp_rec_w), penalty = sum(rp$lp_penalty_w), b0 = rp$B0,
                   b0_se = if (is.null(f)) NA else rp$B0 * f$par[parameter == "log_B0", se],
                   ssb2024 = rp$spawning_biomass_y[69], ssb2024_se = f$ssb_se[69] %||% NA,
                   max_age_taken = max(max_age_taken(rp)), max_sum_rate = max(rowSums(full_rate(rp))))
    }))
    summary_opal = merge(summary_opal, msy, by = "model", all.x = TRUE)       # no MSY for the kept curve: weights by fleet are not reported
    print(summary_opal)

    index_input = copy(index)[, name := index_fleet_name(fleet)]
    # O0 against SS3
    lb = as.data.table(ss3$age$likelihoods_by_fleet)
    d1 = opal_obj(opal_setup(cfgs[["O1"]]))$data
    obs = matrix(d1$lf_obs_flat, nrow = 30)
    saturated = apply(obs, 2, function(n) lgamma(sum(n) + 1) - sum(lgamma(n + 1)) + sum(ifelse(n > 0, n * log(n / sum(n)), 0)))
    sel3 = as.data.table(ss3$age$ageselex)[Factor == "Asel2" & Yr == 1990 & Seas == 1 & Fleet <= 5][order(Fleet)]
    ssb3 = sapply(1956:2025, function(y) ss3_dq(ss3$age, paste0("SSB_", y)))
    o0_check = list(
        ssb = data.table(year = 1956:2025, ss3 = ssb3, opal = o0$report$spawning_biomass_y),
        selectivity = max(abs(o0$report$sel_fya[1:5, 1, ] - as.matrix(sel3[, .SD, .SDcols = as.character(0:15)]))),
        length = data.table(fleet = 1:5, ss3 = unlist(lb[Label == "Length_like", 3:7]),       # opal without its constant
                            opal = as.numeric(tapply(o0$report$lp_lf + saturated, d1$lf_fishery, sum))))
    print(o0_check$ssb[, .(max_pct = max(abs(100 * (opal / ss3 - 1)))), by = .(period = fifelse(year < 1970, "1956-69", "1970-2025"))])
    print(o0_check$length)
    # and against step 06, with selectivity by length
    d3 = opal_obj(opal_setup(parameter_values(cfgs[["O3"]], "B0", init = 1e6, upper = 1e8)))$data
    stopifnot(identical(d3$lf_obs_flat, d1$lf_obs_flat))
    lb = as.data.table(ss3$length$likelihoods_by_fleet)
    ssb3 = sapply(1956:2025, function(y) ss3_dq(ss3$length, paste0("SSB_", y)))
    o0_length_check = rbindlist(lapply(names(o0_by_length), function(k) {
        rp = o0_by_length[[k]]$report
        data.table(model = k, ssb_max_diff = max(abs(rp$spawning_biomass_y / ssb3 - 1)), ssb2024 = rp$spawning_biomass_y[69], ssb2024_ss3 = ssb3[69],
                   fleet = 1:5, length_ss3 = unlist(lb[Label == "Length_like", 3:7]), length_opal = as.numeric(tapply(rp$lp_lf + saturated, d3$lf_fishery, sum)),
                   max_sum_rate = max(rowSums(full_rate(rp))), max_age_taken = max(max_age_taken(rp)), penalty = sum(rp$lp_penalty))
    }))
    print(o0_length_check)

    series = rbindlist(lapply(names(reports), function(j) data.table(
        model = j, year = 1956:2025, ssb = reports[[j]]$spawning_biomass_y, ssb_se = if (j == "O0") NA_real_ else fits[[j]]$ssb_se,
        max_age_taken = c(max_age_taken(reports[[j]]), NA), sum_rate = c(rowSums(full_rate(reports[[j]])), NA))))
    selex = rbindlist(lapply(names(reports), function(j) data.table(
        model = j, fleet = rep(1:5, 16), age = rep(0:15, each = 5), selectivity = as.numeric(reports[[j]]$sel_fya[1:5, 1, ]))))
    ss3_selex = rbindlist(lapply(names(ss3), function(k) {
        x = as.data.table(ss3[[k]]$ageselex)[Factor == "Asel2" & Yr == 1990 & Seas == 1 & Fleet <= 5][order(Fleet)]
        data.table(model = c(age = "07-age-selectivity", length = "06-catch-pulse")[[k]], fleet = rep(1:5, 16), age = rep(0:15, each = 5),
                   selectivity = as.numeric(as.matrix(x[, .SD, .SDcols = as.character(0:15)])))
    }))
    recdevs = rbindlist(lapply(names(fits), function(j) {
        x = fits[[j]]$par[grepl("^rdev", parameter)]
        data.table(model = j, year = 1960:2024, dev = x$estimate, se = x$se)
    }))
    idx = as.data.table(d1$cpue_data)
    # opal's fleet numbers follow its own order: name the series by their years and values
    idx[, name := sapply(split(seq_len(.N), index), function(i) {
        hit = sapply(names(index_fleet), function(k) nrow(fsetdiff(idx[i, .(year = as.integer(year), v = signif(value, 6))],
                     index_input[name == k, .(year = as.integer(year), v = signif(value, 6))])) == 0)
        names(index_fleet)[hit]
    })[as.character(index)]]
    stopifnot(uniqueN(idx$name) == 5)
    index_fit = rbindlist(lapply(names(reports), function(j) data.table(
        model = j, index = idx$name, year = idx$year, obs = idx$value, se = idx$se,
        pred = reports[[j]]$cpue_pred)))
    # lengths summed over years, each sample weighted by its size in O1
    n1 = colSums(obs)
    row_f = split(seq_along(n1), d1$lf_fishery)
    length_fit = rbindlist(lapply(names(reports), function(j) rbindlist(lapply(1:5, function(f) {
        p = matrix(reports[[j]]$lf_pred[[f]], ncol = 30)
        w = n1[row_f[[f]]] / sum(n1[row_f[[f]]])
        o = t(obs[, row_f[[f]]]) / n1[row_f[[f]]]
        data.table(model = j, fleet = f, bin = seq(15, 160, 5), obs = colSums(o * w), pred = colSums(p / rowSums(p) * w))
    }))))
    # selectivity by length of O3 and O3a in natural units (cm)
    sel_length = rbindlist(lapply(c("O3", "O3a", "O3L", "O3La"), function(j) as.data.table(opal_estimates(fits[[j]]$fit, sdreport = FALSE))[
        grepl("^par_sel", engine_name), .(model = j, fleet = version, slot, estimate, at_bound)]))
    print(sel_length)
    # taken from each age class in SS3: largest by year
    cache = list(summary = summary_opal, sel_length = sel_length, starts = rbindlist(lapply(fits, `[[`, "starts")), o0 = o0_check, o0_length = o0_length_check, series = series, selex = selex, ss3_selex = ss3_selex,
                 recdevs = recdevs, index_fit = index_fit, length_fit = length_fit,
                 par = rbindlist(lapply(fits, function(f) data.table(model = f$model, f$par))),
                 biology = as.data.table(ss3$age$endgrowth)[, .(seas = Seas, age = int_Age, m = M, length = Len_Beg, sd = SD_Beg,
                                                                weight = Wt_Beg, spawning = `Mat*Fecund`)],
                 weight_length = as.data.table(ss3$length$endgrowth)[Seas == 1, .(age = int_Age, population = Wt_Beg, fleet_1 = `SelWt:_1`,
                                 fleet_2 = `SelWt:_2`, fleet_3 = `SelWt:_3`, fleet_4 = `SelWt:_4`, fleet_5 = `SelWt:_5`)],
                 session = list(opal = as.character(packageVersion("opal")), opal_commit = fits$O1$opal_commit, r = R.version.string,
                                rtmb = as.character(packageVersion("RTMB")), minutes = sapply(fits, `[[`, "minutes")))
    saveRDS(cache, file.path(dir_cache, "satl-alb-opal-cache.rds"))
    stopifnot(max(abs(o0_check$ssb$opal / o0_check$ssb$ss3 - 1)) < 0.005,              # O0 reproduces SS3
              max(abs(o0_check$length$opal - o0_check$length$ss3)) < 0.2, o0_check$selectivity < 1e-4,
              summary_opal[model == "O1", gradient] < 1e-6, summary_opal[model %in% c("O3", "O4", "O1a", "O3a"), all(gradient < 0.05)])
