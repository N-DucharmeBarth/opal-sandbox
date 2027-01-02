# Nicholas Ducharme-Barth
# 2026/12/25
# Writes, runs and reads the SS3 models of the South Atlantic albacore case study.
# Sourced by 02-build-ss3-rebuild.r and 03-build-ss3-bridge.r, which define
# dir_case and proj_dir.
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0


#_____________________________________________________________________________
# Project paths
    dir_ref   = file.path(dir_case, "model-files", "reference")
    dir_ss3   = file.path(dir_case, "model-files", "ss3")
    dir_cache = file.path(dir_case, "vignettes", "data")
    # SATL_ALB_TMP keeps the sensitivity runs between calls of this script
    dir_tmp   = file.path(Sys.getenv("SATL_ALB_TMP", tempdir()), "satl-alb-sens")
    for (d in c(dir_ss3, dir_cache, dir_tmp)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
    rerun = identical(Sys.getenv("SATL_ALB_RERUN"), "true")
    cores = as.integer(Sys.getenv("SATL_ALB_CORES", "4"))
    exe_src = file.path(proj_dir, "executables", "stock-synthesis", "3.30.23.1",
                        if (.Platform$OS.type == "windows") "ss3_win.exe" else "ss3_linux")
    exe = file.path(tempdir(), basename(exe_src))     # a copy, to be executable
    file.copy(exe_src, exe, overwrite = TRUE)
    Sys.chmod(exe, "0755")

#_____________________________________________________________________________
# Data (01-extract-data.r)
    catch = fread(file.path(dir_ref, "iccat", "catch-by-fleet.csv"))[catch_t > 0]
    index = fread(file.path(dir_ref, "iccat", "indices.csv"))[in_reference_model == TRUE]
    francis = fread(file.path(dir_ref, "iccat", "length-comp-weights.csv"))
    index_fleet = c(CTP_LL_TB1 = 6, CTP_LL_TB2 = 7, JPN_LL_TB2 = 8, BRA_URY_LL = 9, ZAF_BB = 10)
    index[, fleet := index_fleet[index]]
    setorder(index, fleet, year)
    setorder(catch, fleet, year)

#_____________________________________________________________________________
# Settings of the reference model; the sensitivities change one at a time
    ref_set = list(
        lengths   = "length-comps.csv",  # [user decision] as published
        drop      = NULL,                # index left out
        wtlen_b   = 3.0973,              # [P]
        pop_bin   = 1,                   # [F] cm; selectivity drops within 2 cm in SCRS/2026/156 Fig. 11
        spawn     = 1,                   # [A] month
        main_end  = 2020,                # [P] last main recruitment deviation
        bias      = c(1955, 1975, 2018, 2023, 0.45), # [T] bias-adjustment ramp; maximum tuned
        init_se   = 0.01,                # [A] SE of the initial catch
        init_f    = "0 2 0.02 0 99 0 1", # [A] initial F: estimated
        tail      = 0,                   # [A] tail compression
        addtocomp = 0.001,               # [A]
        catch_1956_f3 = 0,               # README A6: SCRS/2026/156 Fig. 2 shows about 1,050 t
        # changed in the bridge to opal only (03-build-ss3-bridge.r)
        recdev_type = 1,                 # 1 = deviations sum to zero, 2 = they need not
        index_month = 7,                 # [A]
        pop_range = c(10, 200),          # [A] cm
        short_season = 0,                # months; > 0: all catch in a first season of this length
        sel_age = FALSE,                 # TRUE: selectivity by age (same forms) instead of by length
        crash_lambda = 1,                # weight of SS3's penalty on catches above the harvest rate cap
        start_from = NULL,               # ss3.par of a finished run with the same parameters: start there
        jitter = 0,                      # SS3 jitter fraction. SS3 seeds the jitter from the clock, in
                                         # seconds, and not from the starter file: `seed` (1 to 16) only
                                         # makes run_model() start runs in different seconds
        seed = -1,
        all_samples = FALSE              # README A5: TRUE adds five samples the paper does not show
    )

#_____________________________________________________________________________
# Write the SS3 files of one model
    write_model = function(dir, set) {
        dir.create(dir, recursive = TRUE, showWarnings = FALSE)
        ix = index[!index %in% set$drop]
        len = fread(file.path(dir_ref, "iccat", set$lengths))[in_paper == TRUE | set$all_samples]
        bins = seq(15, 160, 5)                                         # [P]
        stopifnot(setequal(unique(len$length_bin), bins))
        setorder(len, fleet, year, length_bin)
        names_f = c(paste0("Fleet_0", 1:5), "Indx_CTP_LL_TB1", "Indx_CTP_LL_TB2",
                    "Indx_JPN_LL_TB2", "Indx_BRA_URY_LL", "Indx_ZAF_BB")
        # input sample size: ln(number of fish) [P]; index SE from the CV, at least 0.2 [P]
        comp = len[, .(line = paste(year[1], if (set$short_season > 0) 1 else 7, fleet[1], 0, 0, round(log(n_fish[1]), 4),
                                    paste(n, collapse = " "))), by = .(fleet, year)]$line
        dat = c(
            "#C South Atlantic albacore, rebuilt from public sources; NOT the ICCAT assessment",
            "#C written by case-studies/satl-alb/scripts/02-build-ss3-rebuild.r",
            "1956 #_styr", "2024 #_endyr", if (set$short_season > 0) c("2 #_nseas", paste(set$short_season, 12 - set$short_season, "#_months_per_seas"))
            else c("1 #_nseas", "12 #_months_per_seas"), "2 #_Nsubseasons",
            paste(set$spawn, "#_spawn_month"), "1 #_Nsexes", "15 #_Nages", "1 #_Nareas", "10 #_Nfleets",
            "#_type timing area units need_catch_mult name",
            paste(rep(c(1, 3), each = 5), rep(c(-1, 7), each = 5), 1, rep(c(1, 2), each = 5), 0, names_f),
            "#_year season fleet catch catch_se",
            paste("-999 1 2 2696.2", set$init_se),                     # [P] mean 1956-60 catch of fleet 2
            if (set$catch_1956_f3 > 0) paste(1956, 1, 3, set$catch_1956_f3, 0.01),
            catch[, paste(year, 1, fleet, catch_t, 0.01)],             # [P] CV 0.01
            "-9999 0 0 0 0",
            "#_fleet units errtype sd_report (0 = numbers, 1 = biomass)",
            paste(1:10, c(rep(1, 5), 0, 0, 0, 0, 1), 0, 0),            # [A] longline indices in numbers
            "#_year month index obs se_log",
            ix[, paste(year, set$index_month, fleet, value, round(sqrt(log(1 + cv_used^2)), 5))],
            "-9999 1 1 1 1",
            "0 #_N_discard_fleets", "0 #_use_meanbodywt", "2 #_lbin_method",
            paste(set$pop_bin, "#_binwidth"), paste(set$pop_range, c("#_minimum_size", "#_maximum_size")),
            "1 #_use_lencomp", "#_mintailcomp addtocomp combine_M_F CompressBins CompError ParmSelect minsamplesize",
            rep(paste(set$tail, set$addtocomp, "0 0 0 0 0.001"), 10),
            "30 #_N_lbins", paste(bins, collapse = " "),
            "#_year month fleet sex part Nsamp comps", comp,
            paste("-9999", paste(rep(0, 35), collapse = " ")),
            "0 #_N_agebins", "0 #_MeanSize_at_Age_obs", "0 #_N_environ_variables", "0 #_N_sizefreq_methods",
            "0 #_do_tags", "0 #_morphcomp_data", "0 #_use_selectivity_priors", "999")
        writeLines(dat, file.path(dir, "data.ss"))

        par = function(lo, hi, init, phase, name) {
            paste(lo, hi, init, 0, 99, 0, phase, "0 0 0 0 0 0 0 #", name)
        }
        growth = c(Linf = 121.24, K = 0.238, t0 = -0.891)              # [P] 50th quantile
        len_age0 = growth[["Linf"]] * (1 - exp(growth[["K"]] * growth[["t0"]]))
        mat = c(rep(0, 5), 0.5, rep(1, 10))                            # [P] A50 = 5, A100 = 6 years
        dn = function(f, peak) c(                                      # [P] double normal; starts and bounds [A]
            par(30, 140, peak, 2, paste0("SizeSel_peak_F", f)), par(-12, 4, -3, 3, paste0("SizeSel_top_F", f)),
            par(-2, 9, 5, 3, paste0("SizeSel_ascend_F", f)), par(-2, 9, 4.5, 4, paste0("SizeSel_descend_F", f)),
            par(-15, 5, -15, -4, paste0("SizeSel_start_F", f)), par(-9, 9, -1.5, 4, paste0("SizeSel_end_F", f)))
        # by age [A]: ln(width) at least -1, because whole ages do not tell narrower curves apart (free,
        # the widths run to 0 and there are many minima), and no plateau (not estimable by length either)
        dn_age = function(f, peak) c(
            par(0.5, 14, peak, 2, paste0("AgeSel_peak_F", f)), par(-12, 4, -8, -3, paste0("AgeSel_top_F", f)),
            par(-1, 6, 1, 3, paste0("AgeSel_ascend_F", f)), par(-1, 6, 1.5, 4, paste0("AgeSel_descend_F", f)),
            par(-15, 5, -15, -4, paste0("AgeSel_start_F", f)), par(-9, 9, -1.5, 4, paste0("AgeSel_end_F", f)))
        mirror = function(type) c(paste(type, "0 0 1"), paste(type, "0 0 1"), paste(type, "0 0 2"), paste(type, "0 0 3"), paste(type, "0 0 4"))
        sel = if (!set$sel_age) c(
            "#_size selectivity: indices mirror their fleet [P] SCRS/2026/156 Table 1",
            rep("24 0 0 0", 4), "1 0 0 0", mirror(5),
            "#_age selectivity", rep("0 0 0 0", 10),
            dn(1, 108), dn(2, 108), dn(3, 108), dn(4, 90),
            par(60, 150, 103, 2, "SizeSel_L50_F5"), par(1, 60, 8, 3, "SizeSel_width_F5"),
            rep(c(par(-1, 30, -1, -3, "mirror"), par(-1, 30, -1, -3, "mirror")), 5)) else c(
            "#_size selectivity", rep("0 0 0 0", 10),
            "#_age selectivity: indices mirror their fleet",
            rep("20 0 0 0", 4), "12 0 0 0", mirror(15),
            dn_age(1, 6), dn_age(2, 6), dn_age(3, 6), dn_age(4, 4),
            par(0.5, 14, 7, 2, "AgeSel_A50_F5"), par(0.1, 12, 2, 3, "AgeSel_width_F5"))
        used = unique(ix$fleet)
        ctl = c(
            "#C South Atlantic albacore, rebuilt from public sources; NOT the ICCAT assessment",
            "0 #_wtatage", "1 #_N_growth_patterns", "1 #_N_platoons",
            "4 #_recr_dist_method", "1 #_recr_global_area", "1 #_N_settlement", "0 #_unused",
            "1 1 1 0 #_GPattern month area age",
            "0 #_N_block_patterns", "1 #_time-vary parm bound check", "0 0 0 0 0 #_autogen",
            "2 #_natM_type: Lorenzen", "11 #_reference age",           # [P]
            "1 #_GrowthModel: von Bertalanffy", "0 #_Age_L1", "999 #_Age_L2",
            "-999 #_exponential decay", "0 #_placeholder", "0 #_SD_add_to_LAA", "0 #_CV_pattern",
            "3 #_maturity: vector by age", paste(paste(mat, collapse = " "), "#_ages 0-15"),
            "1 #_first mature age", "1 #_fecundity: proportional to weight", "0 #_hermaphroditism", "1 #_parameter offset",
            par(0.05, 1, 0.36, -3, "NatM at age 11"),                  # [P]
            par(5, 60, round(len_age0, 4), -3, "L at age 0"), par(80, 160, growth[["Linf"]], -3, "Linf"),
            par(0.05, 0.6, growth[["K"]], -3, "K"),
            par(0.01, 0.5, 0.125, -3, "CV young"), par(0.01, 0.5, 0.125, -3, "CV old"),   # [P]
            par(0, 1, 1.3718e-5, -3, "Wtlen a"), par(1, 4, set$wtlen_b, -3, "Wtlen b"),   # [P]
            par(1, 100, 55, -3, "Mat50 (not used)"), par(-3, 3, -0.25, -3, "Mat slope (not used)"),
            par(0, 3, 1, -3, "Eggs a"), par(0, 3, 0, -3, "Eggs b"),
            par(0, 2, 1, -3, "Cohort growth deviation"), par(0.000001, 0.999999, 0.5, -3, "Fraction female"),
            "0 0 0 0 0 0 0 0 0 0 #_seasonal effects",
            "3 #_Beverton-Holt", "0 #_use steepness in initial equilibrium", "0 #_not used",
            par(5, 14, 10.8, 1, "ln R0"), par(0.2, 1, 0.75, -3, "steepness"),               # [P]
            par(0, 2, 0.4, -3, "sigma R"), par(-5, 5, 0, -4, "regime"), par(0, 0, 0, -4, "autocorrelation"),
            paste(set$recdev_type, "#_do_recdev"), "1970 #_first main", paste(set$main_end, "#_last main"), "2 #_phase",
            "1 #_advanced options", "1960 #_first early", "3 #_early phase",             # [P]
            "0 #_forecast phase", "1 #_lambda", paste(set$bias, "#_bias adjustment"),
            "0 #_period of cycles", "-5 #_min recdev", "5 #_max recdev", "0 #_read recdevs",
            "0.2 #_F ballpark", "-1999 #_F ballpark year", # a pulse at the start of the year: SS3's Pope approximation in the short season
            if (set$short_season > 0) c("1 #_F method: Pope", "0.95 #_max harvest rate")
            else c("3 #_F method", "4 #_max F", "5 #_tuning iterations"),
            paste(set$init_f, "#_initial F, fleet 2"),
            "#_fleet link link_info extra_se biasadj float",
            paste(used, 1, 0, 0, 0, 1), "-9999 0 0 0 0 0",
            rep(par(-25, 25, -8, -1, "ln q (analytic)"), length(used)),
            sel,
            "0 #_2D_AR1", "0 #_tags",
            paste(4, francis$fleet, francis$weight, "#_Francis weight"), "-9999 1 0", # [P]
            "1 #_maxlambdaphase", "1 #_sd_offset",
            if (set$crash_lambda != 1) paste("13 1 1", set$crash_lambda, "1 #_crash penalty"), "-9999 1 1 1 1", "0 #_extra SD reporting", "999")
        writeLines(ctl, file.path(dir, "control.ss"))
        writeLines(c("data.ss", "control.ss", paste(as.integer(!is.null(set$start_from)), "#_init values from par file"), "1 #_detail", "1 #_report detail",
            "0 #_checkup", "0 #_parmtrace", "0 #_cumreport", "0 #_prior_like", "1 #_soft_bounds", "1 #_N_bootstraps",
            "10 #_last_estimation_phase", "0 #_MCMC burn", "1 #_MCMC thin", paste(set$jitter, "#_jitter"), "-1 #_minyr_sdreport",
            "2025 #_maxyr_sdreport", "0 #_N_STD_yrs", "1e-04 #_convergence", "0 #_retro_yr", "1 #_min_age_summary_bio",
            "2 #_depl_basis", "1 #_depl_denom_frac", "4 #_SPR_basis",
            "1 #_F units: catch in weight / summary biomass",          # [T] matches the printed F/FMSY by year
            "2 #_F basis: F/FMSY", "0 #_MCMC output", "0 #_ALK tolerance", paste(set$seed, "#_seed"), "3.30"),
            file.path(dir, "starter.ss"))
        # one forecast year, only to report SSB at the start of 2025
        writeLines(c("1", "2", "0.4", "0.4", "0 0 0 0 0 0 0 0 0 0", "1", "2", "1", "1", "0 0 0 0 0 0", "0", "0",
            "0.001", "0.0001", "1", "2", "1", "0", "1", "0", "2025", "0", "0", "2024", "2024", "1", "2",
            "-9999 -1", "-9999 -1", "-9999 -1", "2", "-9999 1 1 0", "999"), file.path(dir, "forecast.ss"))
        if (!is.null(set$start_from)) file.copy(set$start_from, file.path(dir, "ss3.par"), overwrite = TRUE)
        invisible(dir)
    }

    run_model = function(dir, set, hess) {
        if (!rerun && file.exists(file.path(dir, "Report.sso"))) return(invisible(dir))
        write_model(dir, set)
        if (set$jitter > 0) while (floor(as.numeric(Sys.time()) / 2) %% 16 != set$seed %% 16) Sys.sleep(0.1)
        r4ss::run(dir, exe = exe, extras = if (hess) "" else "-nohess", skipfinished = FALSE, verbose = FALSE)
        if (!file.exists(file.path(dir, "Report.sso"))) stop("SS3 did not finish in ", dir, call. = FALSE)
        invisible(dir)
    }

#_____________________________________________________________________________
# Read the results of one model; covar: the run has a Hessian
    get_res = function(j, dir, covar) {
        r = SS_output(dir, covar = covar, verbose = FALSE, printstats = FALSE)
        dq = as.data.table(r$derived_quants)[, .(Label, Value, StdDev = as.numeric(StdDev))]
        v = function(l) dq[Label == l, Value][1]
        s = function(l) dq[Label == l, StdDev][1]
        p = as.data.table(r$parameters)
        lk = r$likelihoods_used
        yrs = 1956:2024
        list(summary = data.table(model = j, nll = lk["TOTAL", "values"], survey = lk["Survey", "values"],
                                  length = lk["Length_comp", "values"], recruitment = lk["Recruitment", "values"],
                                  gradient = r$maximum_gradient_component, ln_r0 = p[Label == "SR_LN(R0)", Value],
                                  ssb0 = v("SSB_Virgin"), ssb0_se = s("SSB_Virgin"), ssb2024 = v("SSB_2024"),
                                  ssb2024_se = s("SSB_2024"), ssb2025 = v("SSB_2025"), ssb_msy = v("SSB_MSY"),
                                  f_fmsy = v("F_2024"), f_fmsy_se = s("F_2024"),
                                  msy = v("Dead_Catch_MSY"), msy_se = s("Dead_Catch_MSY")),
             series = data.table(model = j, year = yrs, ssb = sapply(paste0("SSB_", yrs), v),
                                 ssb_next = sapply(paste0("SSB_", yrs + 1), v), ssb_msy = v("SSB_MSY"),
                                 f_fmsy = sapply(paste0("F_", yrs), v), recruits = sapply(paste0("Recr_", yrs), v)),
             recdevs = p[grepl("RecrDev_[0-9]{4}$", Label), .(model = j, year = as.integer(sub(".*_", "", Label)),
                                                             dev = Value, se = as.numeric(Parm_StDev))],
             selex = as.data.table(r$sizeselex)[Factor == "Lsel" & Yr == 2024 & Fleet <= 5][, model := j],
             cpue = as.data.table(r$cpue)[, .(model = j, fleet = Fleet, name = Fleet_name, year = Yr, obs = Obs,
                                              exp = Exp, se = SE_input)],
             lendbase = as.data.table(r$lendbase)[, .(model = j, fleet = Fleet, year = Yr, bin = Bin, obs = Obs,
                                                      exp = Exp, n = Nsamp_adj)],
             biology = as.data.table(r$endgrowth)[, .(model = j, age = int_Age, length = Len_Beg, weight = Wt_Beg,
                                                      m = M, mature = Age_Mat)],
             par = p[Phase > 0 & !grepl("RecrDev", Label), .(model = j, label = Label, value = Value,
                                                             se = as.numeric(Parm_StDev), min = Min, max = Max)])
    }
