# Nicholas Ducharme-Barth
# 2026-12-25
# Atlantic bigeye tuna: the last bridge step (09-age-selectivity) as an opal model in quarterly steps, evaluated
# at SS3's estimates and fitted, and compared with SS3.
#
# NOT the ICCAT assessment: a rebuild from the published papers and public ICCAT data (README.md).
# Data: ICCAT (www.iccat.int); assessment: SCRS/2025/151 and the 2025 meeting reports.
#
# Needs the opal pre-release v0.2.9001 (commit c03ff47a) in a library of its own, because the
# prebuilt R environment has 0.2.0. OPAL_LIB names it (default /opt/opal-0.2.9001):
#   git clone --branch v0.2.9001 https://github.com/N-DucharmeBarth-NOAA/opal <dir>
#   mkdir -p /opt/opal-0.2.9001 && R CMD INSTALL --library=/opt/opal-0.2.9001 <dir>
# Run 02 and 03 first. ATL_BET_REFIT=true refits.
#
# Models, all with SS3's data, fixed values, bounds, priors and data weights (multinomial):
#   O0   opal evaluated at SS3's estimates, not fitted
#   O1   fitted
#   O3   O1 with selectivity by length, as in the assessment, and opal's use of it
#   O4   O1 with opal's defaults for the data weights: Dirichlet-multinomial length compositions
#        with the dispersion estimated, sample size = number of fish
#   O3L  O3 with the curve by length kept for the lengths and the weight of the catch, as in SS3, where opal reduces
#        it to one value per age. A test: functions of opal are replaced in memory for this fit only
#   O1a, O3a, O3La   only if opal's penalty on the sum of the fleets' harvest rates is not 0 in O1, O3 or O3L: the same
#        with SS3's limit, at most 95% of each age summed over fleets. Also a test in memory
#        (both tests: shared/ss3-to-opal/opal-test-variants.R)
# Each is fitted from SS3's estimates and from five random starts (opal_jitter()); the best is kept.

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
    dir_case = file.path(proj_dir, "case-studies", "atl-bet")
    source(file.path(dir_case, "scripts", "ss3-model-functions.r"))
    source(file.path(proj_dir, "shared", "ss3-to-opal", "opal-test-variants.R"))
    refit = identical(Sys.getenv("ATL_BET_REFIT"), "true")
    steps = 1:296                                       # quarters, 1950 Q1 - 2023 Q4
    n_f = 25L                                           # 22 fleets and the later parts of 3, 6 and 8
    fleets = make.names(tolower(c(fleet_names[1:22], paste0(fleet_names[split_fleets$parent], "_late"))))
    index_fleet = c(longline = 11L, buoy = 4L)          # selectivity of the indices; SS3 fleets 11 and 26
    # opal's settings that follow SS3 (used by get_cfg and the vignette)
    half_width = function(p) sqrt(log(2) * exp(p))      # SS3's ln(width) -> cm to half height

#_____________________________________________________________________________
# Read SS3
    ss3 = lapply(c(age = "09-age-selectivity", length = "08-catch-pulse"), function(j)
        SS_output(file.path(Sys.getenv("ATL_BET_SS3_DIR", dir_ss3), j), covar = FALSE, verbose = FALSE, printstats = FALSE))
    # SS3's selectivity parameters by fleet and slot, with bounds and priors
    sel_slots = c(peak = "DblN_peak", plateau_fraction = "DblN_top_logit", ascending_width = "DblN_ascend_se",
                  descending_width = "DblN_descend_se", start = "DblN_start_logit", end = "DblN_end_logit",
                  l50 = "inflection", l95 = "95%width")
    ss3_sel = function(r, by) {
        x = as.data.table(r$parameters)[grepl(if (by == "age") "^Age_" else "^Size_", Label)]
        x[, fleet := as.integer(sub(".*\\(([0-9]+)\\)$", "\\1", Label))]
        x[, slot := names(sel_slots)[vapply(Label, function(l) which(vapply(sel_slots, grepl, NA, x = l, fixed = TRUE)), 0L)]]
        x[, .(fleet, slot, value = Value, min = Min, max = Max, estimate = Phase > 0,
              prior = fifelse(Pr_type == "Normal", Prior, NA_real_), prior_sd = Pr_SD)]
    }
    ss3_dq = function(r, label) r$derived_quants$Value[r$derived_quants$Label == label]

#_____________________________________________________________________________
# Data: SS3's input, as opal's calendar tables; a quarter is dated by its first month
    late = function(fleet, year) {                             # fleet number after the split in time
        for (i in seq_len(nrow(split_fleets))) fleet[fleet == split_fleets$parent[i] & year >= split_fleets$from[i]] = split_fleets$fleet[i]
        fleet
    }
    len = copy(comps)[n_corrected > 0]
    len[, count := n_corrected / sum(n_corrected) * round(log(n_fish), 4), by = .(fleet, year, quarter)]   # input sample size ln(fish)
    # as in SS3 step 07: without the samples of quarters in which the fleet has no catch
    len = len[catch[catch_t > 0, .(fleet, year, quarter)], on = .(fleet, year, quarter), nomatch = NULL]
    len[, f := late(fleet, year)]
    full = unique(len[, .(f, year, quarter)])[, .(length_bin = bins), by = .(f, year, quarter)]
    len = len[full, on = .(f, year, quarter, length_bin)][is.na(count), count := 0]
    len[, n_fish := max(n_fish, na.rm = TRUE), by = .(f, year, quarter)]
    index_input = rbind(index_ll[year >= 1959, .(name = "longline", year, quarter = 3L, value = index, cv)],
                        index_fob[!is.na(buoy), .(name = "buoy", year, quarter, value = buoy, cv = buoy_cv)])
    get_data = function(all_fish = FALSE) {                    # all_fish: sample size = number of fish
        opal_data(
            fleets = rbind(data.table(fleet = fleets, type = "fishery", units = "t"),
                           data.table(fleet = names(index_fleet), type = "survey", units = NA)),
            catch = catch[catch_t > 0, .(fleet = fleets[late(fleet, year)], year, month = quarter * 3L - 2L, value = catch_t, units = "t")],
            indices = index_input[, .(index = name, fleet = name, year, month = quarter * 3L - 2L, value,
                                      sd_log = round(sqrt(log(1 + cv^2)), 4), units = fifelse(name == "buoy", "t", "numbers"))],
            compositions = len[, .(fleet = fleets[f], type = "length", year, month = quarter * 3L - 2L, bin_lower = length_bin,
                                   bin_upper = length_bin + 4, count = if (all_fish) count / sum(count) * n_fish else count,
                                   bin_units = "cm"), by = .(ff = f, y = year, q = quarter)][, !c("ff", "y", "q")])
    }

# Biology: SS3's values at the start of the quarter (natural mortality of the long season, in which the quarter's
# mortality takes place; opal takes rates per year). opal's first age class, 0.25 years, is SS3's age 0
    n_a = 44L
    get_biology = function(r) {
        eg = as.data.table(r$endgrowth)
        l0 = round(richards(0), 4); l_last = richards(43 / 4)
        biology(natural_mortality = 4 * eg[Seas == 2, M], growth_form = "richards",
                growth = c(L1 = l0, L2 = l_last, k = 0.42, A1 = 0.25, A2 = 11, b = 0.00034),
                growth_cv = c(0.1, 0.1 + (0.067 - 0.1) * (l_last - l0) / (178.6 - l0)),   # SS3: linear in length up to L-infinity
                maturity = as.numeric(eg[Seas == 1, `Mat*Fecund`] > 0), length_weight = c(a = 2.396e-5, b = 2.9774),
                steepness = 0.8, sigma_r = sigma_quarter, weight = eg[Seas == 1, Wt_Beg],
                spawning_potential = eg[Seas == 1, `Mat*Fecund`], n_age = n_a)
    }

#_____________________________________________________________________________
# Configuration: SS3's structure with the parameter values of the SS3 run r
    get_cfg = function(r, by = "age", all_fish = FALSE) {
        cfg = opal_config(get_data(all_fish), dt = 0.25, catch_method = "harvest_rate", biology = get_biology(r),
                          first_year = 1950, last_year = 2023, length_bins = c(start = 20, width = 4, count = 51))
        cfg = weights(cfg, "length_composition", distribution = "multinomial")
        w = rbind(francis[, .(fleet, weight)], francis[match(split_fleets$parent, fleet), .(fleet = split_fleets$fleet, weight)])
        w = w[fleet %in% unique(len$f)]
        w[fleet == 7, weight := 1]                                     # as in the SS3 models: not printed
        cfg = weights(cfg, "length_composition",                       # opal divides by var_adjust, SS3 multiplies
                      var_adjust = setNames(1 / round(w$weight, 4), fleets[w$fleet]))
        cfg = weights(cfg, "index", "longline", lambda = 10)           # as in the assessment
        # selectivity: SS3's forms, estimates, bounds and priors. Ages: SS3's are in quarters from 0, opal's in years
        # from 0.25
        sel = paste0("selectivity_", by)
        age = by == "age"
        x = ss3_sel(r, by)
        own = setdiff(seq_len(n_f), 21L)                               # 21 and the indices use another fleet's curve
        is_log = own %in% x[slot == "l50", fleet]
        cfg = form(cfg, sel, fleets[own[!is_log]], form = "double_normal")
        if (age) cfg = form(cfg, sel, fleets[own[is_log]], form = "logistic")
        cfg = vary(cfg, sel, fleets[21], by = by_mirror(fleets[18]))
        for (i in names(index_fleet)) cfg = vary(cfg, sel, i, by = by_mirror(fleets[index_fleet[[i]]]))
        for (p in c("B0", "selectivity", "catchability", "growth_L1", "growth_L2", "growth_k", "growth_cv_1", "growth_cv_2", "growth_richards_b"))
            cfg = priors(cfg, p, prior = "none")
        natural = function(v, slot) switch(slot,
            peak = , l50 = if (age) (v + 1) / 4 else v,
            ascending_width = , descending_width = half_width(v) / if (age) 4 else 1,
            l95 = if (age) v / 4 else v,
            plogis(v))
        for (i in seq_len(nrow(x))[x$fleet %in% own]) {
            s = x$slot[i]; f = fleets[x$fleet[i]]
            k = c(l50 = 1L, l95 = 2L, setNames(1:6, names(sel_slots)[1:6]))[[s]]
            cfg = parameter_values(cfg, "selectivity", version = f, index = k, init = natural(x$value[i], s),
                                   lower = natural(x$min[i], s), upper = natural(x$max[i], s), estimate = x$estimate[i])
            if (x$estimate[i] && !is.na(x$prior[i])) {
                # SS3's normal priors on its own scales. A half-width is exp(value / 2) times a constant, so its
                # log has half the SD. The width of a logistic is the exception: lognormal here, normal in SS3
                type = if (s %in% c("peak", "l50")) "normal" else if (s %in% c("ascending_width", "descending_width", "l95")) "lognormal" else "logitnormal"
                sd = if (type == "normal" && age) x$prior_sd[i] / 4 else if (s %in% c("ascending_width", "descending_width")) x$prior_sd[i] / 2 else
                    if (s == "l95") x$prior_sd[i] / x$prior[i] else x$prior_sd[i]
                cfg = priors(cfg, "selectivity", version = f, index = k, prior = type, par1 = natural(x$prior[i], s), par2 = sd)
            }
        }
        cfg = parameter_values(cfg, "B0", init = ss3_dq(r, "SSB_Virgin"))
        # deviations: SS3's of 1974-2023 (the last four are its "late" ones), none before; SS3's bias adjustment by step
        rec = as.data.table(r$recruit)[Yr %in% (steps + 1)]
        est = rec$Yr %in% step_of(1974L, 1L):296L
        cfg = parameter_values(cfg, "recruitment_deviation", init = fifelse(est, rec$dev, 0), estimate = est)
        cfg = parameter_values(cfg, "recruitment_bias_adjustment", init = fifelse(est, rec$biasadjuster, 0))
        cfg = initial_state(cfg, initial_f = 0)                        # unfished in 1950
        # catchability: the longline index changes in 1979. opal divides the prediction by its mean over the block
        cfg = vary(cfg, "catchability", "longline", by = by_blocks(1979))
        q = as.data.table(r$cpue)[Use == 1, .(fleet = Fleet, step = Yr, exp = Exp, q = Calc_Q)]
        q = q[, .(value = mean(exp)), by = .(fleet, block = fifelse(fleet == 11 & step >= step_of(1979L, 1L), 2L, 1L))]
        stopifnot(nrow(q) == 3L)
        v = as.data.table(cfg$versions)[quantity == "catchability", version]
        v_ll = sort(grep("longline", v, value = TRUE))
        for (b in 1:2) cfg = parameter_values(cfg, "catchability", version = v_ll[b], init = q[fleet == 11 & block == b, value])
        cfg = parameter_values(cfg, "catchability", version = grep("buoy", v, value = TRUE), init = q[fleet != 11, value])
        cfg
    }

    cfgs = list()
    cfgs[["O1"]] = get_cfg(ss3$age)
    cfgs[["O3"]] = get_cfg(ss3$length, by = "length")
    cfgs[["O4"]] = weights(get_cfg(ss3$age, all_fish = TRUE), "length_composition",
                           distribution = "dirichlet_multinomial", var_adjust = 1)
    cfgs[["O1a"]] = cfgs[["O1"]]
    for (j in c("O3a", "O3L", "O3La")) cfgs[[j]] = cfgs[["O3"]]
    variant = function(j) {                                    # in the forked process of a fit
        if (grepl("a$", j)) opal_limit_by_age()
        if (grepl("L", j)) opal_keep_length_curve(function(l) 2.396e-5 * l^2.9774)
    }

#_____________________________________________________________________________
# Evaluate at the starting values (no fit)
    get_report = function(cfg, b0 = NULL) {
        # opal stops when a model's starting value is not finite, so it is built with a large B0
        # and evaluated at the real one
        target = b0 %||% as.data.table(cfg$parameters)[parameter == "B0", init]
        ob = opal_build(opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1e7, upper = 1e9))))
        obj = opal_rtmb(ob)
        p = obj$par
        p[["log_B0"]] = log(target)
        list(nll = as.numeric(obj$fn(p)), report = obj$report(p), gradient = as.numeric(obj$gr(p)))
    }
    o0 = get_report(cfgs[["O1"]])
    # the same at SS3's estimates of step 08, with selectivity by length: opal as it is, and with the curve kept
    o0_by_length = parallel::mclapply(c(O0_length = "O3", O0_length_kept = "O3L"), function(j) {variant(j); get_report(cfgs[[j]])},
                                      mc.cores = min(2L, cores), mc.preschedule = FALSE)

#_____________________________________________________________________________
# Fit
    dir_fits = file.path(dir_case, "model-files", "opal")
    dir.create(dir_fits, recursive = TRUE, showWarnings = FALSE)
    # Standard errors: from the Hessian of the parameters the data determine. Held where they are:
    # parameters on a bound, and those that carry a direction without curvature (e.g. a plateau)
    n_jitter = as.integer(Sys.getenv("ATL_BET_JITTER", "5"))
    fit_one = function(j) {
        f = file.path(dir_fits, paste0("atl-bet-", tolower(j), "-fit.rds"))
        if (!refit && file.exists(f)) return(readRDS(f))
        t0 = proc.time()[["elapsed"]]
        variant(j)
        ob = opal_build(opal_obj(opal_setup(cfgs[[j]])))
        from = opal_jitter(ob, n = n_jitter, scale = c(log_B0 = 0.2, par_sel = 0.5, rdev_y = 0.1), seed = 20261225L)
        names(from)[1] = "SS3"
        # a start at which opal is not finite (too little fish for the catch) is moved to a larger B0
        run = function(k) {
            for (up in log(c(1, 1.2, 1.5, 2))) {
                x = from[k]
                x[[1]][["log_B0"]] = x[[1]][["log_B0"]] + up
                fit = tryCatch(suppressWarnings(opal_fit(ob, start = x, newton_steps = 3, control = list(eval.max = 5000, iter.max = 5000))),
                               error = function(e) conditionMessage(e))
                if (!is.character(fit)) {
                    obj = opal_rtmb(fit)
                    p = obj$env$last.par.best
                    return(list(fit = fit, par = p, nll = as.numeric(obj$fn(p))))
                }
            }
            fit
        }
        runs = lapply(seq_along(from), run)
        ok = vapply(runs, is.list, NA)
        starts = data.table(model = j, start = names(from), nll = vapply(runs, function(x) if (is.list(x)) x$nll else NA_real_, 0),
                            b0 = vapply(runs, function(x) if (is.list(x)) exp(x$par[["log_B0"]]) else NA_real_, 0),
                            ssb2023 = vapply(runs, function(x) if (is.list(x)) opal_rtmb(x$fit)$report(x$par)$spawning_biomass_y[293] else NA_real_, 0),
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
    run_fits = function(models) {
        out = parallel::mclapply(setNames(nm = models), function(j) try(fit_one(j)), mc.cores = cores, mc.preschedule = FALSE)
        bad = vapply(out, inherits, NA, "try-error")
        if (any(bad)) stop(paste(names(out)[bad], unlist(out[bad]), collapse = "\n"))
        out
    }
    fits = run_fits(c("O1", "O3", "O4", "O3L"))
    at_limit = names(Filter(function(f) sum(f$report$lp_penalty) > 1e-6, fits[c("O1", "O3", "O3L")]))
    if (length(at_limit)) fits = c(fits, run_fits(paste0(at_limit, "a")))
    print(rbindlist(lapply(fits, `[[`, "starts")))

#_____________________________________________________________________________
# Results for the vignette. Quarterly steps: SSB2023 is at the start of 2023 (step 293), MSY four times a quarter's
    y_of = function(step) 1950 + (step - 1) / 4
    # full harvest rates (at selectivity 1) by step and fleet
    full_rate = function(rp) sapply(seq_len(n_f), function(f) {
        k = which.max(rp$sel_fya[f, 1, ])
        rp$hrate_ysfa[steps, 1, f, k] / rp$sel_fya[f, 1, k]
    })
    max_age_taken = function(rp) apply(apply(rp$hrate_ysfa[steps, 1, , ], c(1, 3), sum), 1, max)
    reports = c(list(O0 = o0$report), lapply(fits, `[[`, "report"))
    # MSY for the fleets' shares of the harvest rate in the last quarter, as in SS3; opal_msy()'s equations
    msy = rbindlist(lapply(grep("L", names(reports), value = TRUE, invert = TRUE), function(j) {     # not for O3L: weights by fleet are not reported
        rp = reports[[j]]
        w = full_rate(rp)[296, ]; w = w / sum(w)
        eq = function(u) opal:::.opal_equilibrium(u, w, rp$sel_fya[seq_len(n_f), 296, ], rp$weight_fya_mod[seq_len(n_f), 296, ], rp$M_a,
                                                  rp$spawning_potential_a, rp$alpha, rp$beta, 1)
        u = optimise(function(u) -eq(u)$yield, c(0, 1), tol = 1e-9)$minimum
        data.table(model = j, msy = 4 * eq(u)$yield, ssb_msy = eq(u)$spawning, u_msy = u)
    }))
    summary_opal = rbindlist(lapply(names(reports), function(j) {
        rp = reports[[j]]; f = if (j == "O0") NULL else fits[[j]]
        data.table(model = j, nll = if (is.null(f)) o0$nll else f$nll, gradient = f$gradient %||% NA,
                   on_bound = if (is.null(f)) NA else sum(f$par$on_bound), no_curvature = if (is.null(f)) NA else sum(f$par$held & !f$par$on_bound),
                   length = sum(rp$lp_lf_w), survey = sum(rp$lp_cpue_w), recruitment = sum(rp$lp_rec_w), prior = sum(rp$lp_prior_w),
                   penalty = sum(rp$lp_penalty_w), b0 = rp$B0, b0_se = if (is.null(f)) NA else rp$B0 * f$par[parameter == "log_B0", se],
                   ssb2023 = rp$spawning_biomass_y[293], ssb2023_se = f$ssb_se[293] %||% NA,
                   max_age_taken = max(max_age_taken(rp)), max_sum_rate = max(rowSums(full_rate(rp))))
    }))
    summary_opal = merge(summary_opal, msy, by = "model", all.x = TRUE)
    print(summary_opal)

    # O0 against SS3
    lb = as.data.table(ss3$age$likelihoods_by_fleet)[Label == "Length_like"]
    d1 = opal_obj(opal_setup(cfgs[["O1"]]))$data
    f_len = as.integer(names(table(d1$lf_fishery)))
    obs = matrix(d1$lf_obs_flat, nrow = 51)
    saturated = apply(obs, 2, function(n) lgamma(sum(n) + 1) - sum(lgamma(n + 1)) + sum(ifelse(n > 0, n * log(n / sum(n)), 0)))
    get_selex = function(r) {
        x = as.data.table(r$ageselex)[Factor == "Asel2" & Yr == 200 & Seas == 1 & Fleet <= n_f][order(Fleet)]
        as.matrix(x[, .SD, .SDcols = as.character(0:43)])
    }
    ssb3 = sapply(1:297, function(y) ss3_dq(ss3$age, paste0("SSB_", y)))
    o0_check = list(
        ssb = data.table(year = y_of(1:297), ss3 = ssb3, opal = o0$report$spawning_biomass_y),
        selectivity = max(abs(o0$report$sel_fya[seq_len(n_f), 1, ] - get_selex(ss3$age))),
        length = data.table(fleet = f_len, ss3 = unlist(lb[, .SD, .SDcols = names(ss3$age$likelihoods_by_fleet)[2L + f_len]]),   # opal without its constant
                            opal = as.numeric(tapply(o0$report$lp_lf + saturated, d1$lf_fishery, sum))),
        survey = {                                                     # with the weight of 10, without opal's constant
            w = ifelse(d1$cpue_data[, "fishery"] == n_f + 1L, 10, 1)
            c(ss3 = ss3$age$likelihoods_used["Survey", "values"], opal = sum(o0$report$lp_cpue_w) - sum(w) * log(2 * pi) / 2)
        },
        msy = c(opal = summary_opal[model == "O0", msy], ss3 = 4 * ss3_dq(ss3$age, "Dead_Catch_MSY"), ssb_msy_ss3 = ss3_dq(ss3$age, "SSB_MSY")))
    print(o0_check$ssb[, max(abs(100 * (opal / ss3 - 1)))])
    # and against step 08, with selectivity by length
    lb = as.data.table(ss3$length$likelihoods_by_fleet)[Label == "Length_like"]
    d3 = opal_obj(opal_setup(cfgs[["O3"]]))$data
    stopifnot(identical(d3$lf_obs_flat, d1$lf_obs_flat))
    ssb3 = sapply(1:297, function(y) ss3_dq(ss3$length, paste0("SSB_", y)))
    o0_length_check = rbindlist(lapply(names(o0_by_length), function(k) {
        rp = o0_by_length[[k]]$report
        data.table(model = k, ssb_max_diff = max(abs(rp$spawning_biomass_y / ssb3 - 1)), ssb2023 = rp$spawning_biomass_y[293], ssb2023_ss3 = ssb3[293],
                   fleet = f_len, length_ss3 = unlist(lb[, .SD, .SDcols = names(ss3$length$likelihoods_by_fleet)[2L + f_len]]),
                   length_opal = as.numeric(tapply(rp$lp_lf + saturated, d3$lf_fishery, sum)),
                   max_sum_rate = max(rowSums(full_rate(rp))), max_age_taken = max(max_age_taken(rp)), penalty = sum(rp$lp_penalty))
    }))
    print(o0_length_check)
    print(o0_check$length); print(o0_check$survey); print(o0_check$msy); print(o0_check$selectivity)

    series = rbindlist(lapply(names(reports), function(j) data.table(
        model = j, year = y_of(1:297), ssb = reports[[j]]$spawning_biomass_y, ssb_se = if (j == "O0") NA_real_ else fits[[j]]$ssb_se,
        max_age_taken = c(max_age_taken(reports[[j]]), NA), sum_rate = c(rowSums(full_rate(reports[[j]])), NA))))
    long_selex = function(m, j) data.table(model = j, fleet = rep(seq_len(n_f), n_a), age = rep(1:n_a, each = n_f) / 4 - 0.25, selectivity = as.numeric(m))
    selex = rbindlist(lapply(names(reports), function(j) long_selex(reports[[j]]$sel_fya[seq_len(n_f), 1, ], j)))
    ss3_selex = rbind(long_selex(get_selex(ss3$age), "09-age-selectivity"), long_selex(get_selex(ss3$length), "08-catch-pulse"))
    recdevs = rbindlist(lapply(names(fits), function(j) {
        x = fits[[j]]$par[grepl("^rdev", parameter) & !is.na(estimate)]
        data.table(model = j, step = step_of(1974L, 1L):296L, dev = x$estimate, se = x$se)
    }))
    idx = as.data.table(d1$cpue_data)
    idx[, name := c("longline", "buoy")[fishery - n_f]]
    stopifnot(all(signif(idx[order(name, ts), value], 6) == signif(index_input[order(name, year, quarter), value], 6)))
    index_fit = rbindlist(lapply(names(reports), function(j) data.table(
        model = j, index = idx$name, year = y_of(idx$ts), obs = idx$value, se = idx$se, pred = reports[[j]]$cpue_pred)))
    # lengths summed over time, each sample weighted by its size in O1
    n1 = colSums(obs)
    row_f = split(seq_along(n1), d1$lf_fishery)
    length_fit = rbindlist(lapply(names(reports), function(j) rbindlist(lapply(seq_along(f_len), function(i) {
        p = matrix(reports[[j]]$lf_pred[[i]], ncol = 51)
        w = n1[row_f[[i]]] / sum(n1[row_f[[i]]])
        o = t(obs[, row_f[[i]], drop = FALSE]) / n1[row_f[[i]]]
        data.table(model = j, fleet = f_len[i], bin = bins, obs = colSums(o * w), pred = colSums(p / rowSums(p) * w))
    }))))
    # selectivity in natural units (cm; years)
    sel_par = rbindlist(lapply(setdiff(names(fits), "O4"), function(j) suppressMessages(as.data.table(opal_estimates(fits[[j]]$fit, sdreport = FALSE)))[
        grepl("^par_sel", engine_name), .(model = j, fleet = version, slot, estimate, at_bound)]))
    cache = list(summary = summary_opal, sel_par = sel_par, starts = rbindlist(lapply(fits, `[[`, "starts")), o0 = o0_check, o0_length = o0_length_check, series = series,
                 selex = selex, ss3_selex = ss3_selex, recdevs = recdevs, index_fit = index_fit, length_fit = length_fit,
                 fleets = data.table(fleet = seq_len(n_f), name = fleets),
                 par = rbindlist(lapply(fits, function(f) data.table(model = f$model, f$par))),
                 biology = as.data.table(ss3$age$endgrowth)[, .(seas = Seas, age = int_Age / 4, m = 4 * M, length = Len_Beg, sd = SD_Beg,
                                                                weight = Wt_Beg, spawning = `Mat*Fecund`)],
                 weight_length = melt(as.data.table(ss3$length$endgrowth)[Seas == 1, c("int_Age", "Wt_Beg", grep("^SelWt", names(ss3$length$endgrowth), value = TRUE)), with = FALSE],
                                      id.vars = c("int_Age", "Wt_Beg"), variable.name = "fleet", value.name = "weight"),
                 session = list(opal = as.character(packageVersion("opal")), opal_commit = fits$O1$opal_commit, r = R.version.string,
                                rtmb = as.character(packageVersion("RTMB")), minutes = sapply(fits, `[[`, "minutes")))
    saveRDS(cache, file.path(dir_cache, "atl-bet-opal-cache.rds"))
    stopifnot(max(abs(o0_check$ssb$opal / o0_check$ssb$ss3 - 1)) < 0.001,              # O0 reproduces SS3
              max(abs(o0_check$length$opal - o0_check$length$ss3)) < 3, abs(o0_check$msy[["opal"]] / o0_check$msy[["ss3"]] - 1) < 0.001, o0_check$selectivity < 1e-3,
              summary_opal[model != "O0", all(gradient < 0.05)])
