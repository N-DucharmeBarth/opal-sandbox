# Nicholas Ducharme-Barth
# 2026/12/25
# Rebuild the Stock Synthesis reference case of the July 2025 ICCAT Atlantic
# bigeye tuna assessment from the reports and ICCAT's public files, and compare
# it with the printed results. The authors' SS3 files are not public: this is a
# rebuild, NOT the ICCAT assessment.
#
# Settings are marked in the code: [P] printed in SCRS/2025/151 (P151) or the
# meeting reports, [D] derived from printed numbers, [T] tuned to printed
# results, [A] assumption. README.md gives the pages, reasons and effects.
#
# Models (all with the lengths AS PUBLISHED, column n of length-comps.csv):
#   00-rebuild       reference case, run 09_Francis of P151 Table 3
#   sensitivities    the runs of P151 Table 3 with other M, steepness or index,
#                    and settings that are not printed; run in a temporary
#                    directory from the estimates of 00-rebuild, results kept
#
# Finished models are skipped unless ATL_BET_RERUN=true.
# ATL_BET_CORES (default 4) models run at the same time.
#
# OUTPUTS:
#   case-studies/atl-bet/model-files/ss3/00-rebuild/
#   case-studies/atl-bet/vignettes/data/atl-bet-ss3-rebuild-cache.rds
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

#_____________________________________________________________________________
# Packages
    library(data.table)
    library(r4ss)

#_____________________________________________________________________________
# Project paths
    proj_dir  = this.path::this.proj()
    dir_case  = file.path(proj_dir, "case-studies", "atl-bet")
    dir_ref   = file.path(dir_case, "model-files", "reference")
    dir_ss3   = file.path(dir_case, "model-files", "ss3")
    dir_cache = file.path(dir_case, "vignettes", "data")
    # ATL_BET_TMP keeps the sensitivity runs between calls of this script
    dir_tmp   = file.path(Sys.getenv("ATL_BET_TMP", tempdir()), "atl-bet-sens")
    for (d in c(dir_ss3, dir_cache, dir_tmp)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
    rerun = identical(Sys.getenv("ATL_BET_RERUN"), "true")
    cores = as.integer(Sys.getenv("ATL_BET_CORES", "4"))
    exe_src = file.path(proj_dir, "executables", "stock-synthesis", "3.30.23.1",
                        if (.Platform$OS.type == "windows") "ss3_win.exe" else "ss3_linux")
    exe = file.path(tempdir(), basename(exe_src))     # a copy, to be executable
    file.copy(exe_src, exe, overwrite = TRUE)
    Sys.chmod(exe, "0755")

#_____________________________________________________________________________
# Data (01-extract-data.r) and printed estimates
    catch = fread(file.path(dir_ref, "iccat", "catch-by-fleet.csv"))
    comps = fread(file.path(dir_ref, "iccat", "length-comps.csv"))
    francis = fread(file.path(dir_ref, "iccat", "length-comp-weights.csv"))
    index_ll = fread(file.path(dir_ref, "reports", "index-longline-scrs151-table3.csv"))
    index_fob = fread(file.path(dir_ref, "reports", "index-fob-scrs151-table4.csv"))
    table5 = fread(file.path(dir_ref, "reports", "parameters-scrs151-table5.csv"))
    setorder(catch, fleet, year, quarter)
    fleet_names = c("PS_6485", "PS_8690", "PS_FSC_9123", "PS_FOB_9123", "BBPS_Ghana", "BB_South_Dakar",
                    "BB_North_Dakar_6280", "BB_North_Dakar_8123", "BB_North_Azores", "LL_Japan_N", "LL_Japan_TRO",
                    "LL_Japan_S", "LL_CTP_N", "LL_CTP_TRO", "LL_CTP_S", "RR_West", "PS_West", "LL_Other_N",
                    "LL_Other_TRO", "LL_Other_S", "HL_BRA", "OTH", "FOB_index")
    bins = seq(20, 220, 4)                                             # [P]
    f_spline = c(1:6, 17, 22)                                          # [P] SA Table 4
    f_logistic = 14:15                                                 # [P]
    f_dn = setdiff(1:22, c(f_spline, f_logistic, 21))                  # [P]

#_____________________________________________________________________________
# Settings of the reference case; the sensitivities change one at a time
    ref_set = list(
        lengths  = "n",                      # [user decision] as published
        m        = 0.32,                     # [P] mean over ages 4-10, Lorenzen
        h        = 0.8,                      # [P]
        fob      = "buoy",                   # [P] echosounder buoy index
        ll_early = TRUE,                     # [P] P151 Figure 7: longline index of 1959-1978
        ll_month = 7,                        # [A] month of the yearly longline index
        ll_units = 0,                        # [P] DP Table 6: index in numbers (0); 1 = biomass
        maturity = c(0, 0, 0, 0.5, 1),       # [D] from the printed SSB0 per recruit, ages 0, 1, ...
        bias     = c(1915, 1978, 2021, 2035, 0.987), # [D] from P151 Table 6 and Figure 13
        walk     = c("peak", "top"),         # [D] fleet 8, random walk: P151 Figure 10 against Table 5
        walk_se  = c(3, 1),                  # [A]
        pop_bin  = 2,                        # [A] cm
        tail     = 0,                        # [A] tail compression
        addtocomp = 1e-4,                    # [A]
        weight_f7 = 1,                       # [A] Francis weight of fleet 7
        jitter   = 0,                        # SS3 jitter fraction. SS3 ignores the seed and seeds from the
                                             # clock in seconds; the 8 stored runs all differ
        seed     = -1
    )

#_____________________________________________________________________________
# Pieces of the SS3 files
    # parameter line: SD > 0 adds a normal prior; use = columns 8-14
    par = function(lo, hi, init, phase, name, prior = 0, sd = 0, use = "0 0 0 0 0 0 0") {
        if (sd > 0) paste(lo, hi, init, prior, sd, 6, phase, use, "#", name)
        else paste(lo, hi, init, 0, 99, 0, phase, use, "#", name)
    }
    printed = function(fleet) table5[grepl(sprintf("(%d)", fleet), parameter, fixed = TRUE) & !grepl("BLK|LnQ", parameter)]

    # Double normal. Priors where P151 Table 5 has them: mean = the printed
    # estimate, SD = 10% of it (as in Table 12 of the 2021 report) [D]
    double_normal = function(f, set) {
        p = printed(f)
        one = function(key, label, lo, hi, phase) {
            x = p[grepl(key, parameter)]
            walk = match(label, set$walk)
            par(lo, hi, x$estimate, phase, paste0(label, "_F", f), prior = x$estimate,
                sd = if (x$prior == "Normal") round(0.1 * abs(x$estimate), 4) else 0,
                use = if (f == 8 && !is.na(walk)) "0 3 2013 2023 5 0 0" else "0 0 0 0 0 0 0")
        }
        c(one("peak", "peak", 25, 190, 2), one("top_logit", "top", -20, 4, 3),
          one("ascend", "ascend", -1, 10, 3), one("descend", "descend", -1, 12, 4),
          par(-999, 9, -999, -4, "start"), par(-999, 9, -999, -4, "end"))
    }
    logistic = function(f) {
        p = printed(f)
        c(par(60, 180, p$estimate[1], 2, paste0("L50_F", f)),
          par(1, 60, p$estimate[2], 3, paste0("width_F", f), p$estimate[2], round(0.1 * p$estimate[2], 3)))
    }
    # Cubic spline with five knots [P]. Knots at 2.5, 26.25, 50, 73.75 and 97.5% of the pooled
    # lengths, SS3's own rule [A]; the flat right ends of P151 Figure 10 start near our last knots.
    # The value at the third knot is fixed, the others have weak priors [A]. The printed gradients
    # belong to the authors' knots: they only centre weak priors here.
    knots = function(f, len) {
        x = len[fleet == f, .(w = sum(n / n_fish * log(n_fish))), keyby = length_bin]
        round(approx(c(0, cumsum(x$w) / sum(x$w)), c(x$length_bin[1], x$length_bin + 4),
                     c(0.025, 0.2625, 0.5, 0.7375, 0.975), ties = "ordered")$y, 1)
    }
    start_value = function(f) switch(as.character(f), "3" = c(-2.5, -1, -1.5, -1, -2), "6" = c(-2.5, -1, -1, -2, -3),
                                     "22" = c(-3, -1.5, -1, -1, -2), c(-4, -2, -1, -1.5, -3))
    spline = function(f, len, block = 0) {
        g = if (f == 5) c(0.3, -0.05) else printed(f)[grepl("Grad", parameter), estimate]
        v = start_value(f)
        c(par(0, 3, 0, -3, "spline code"),
          par(-0.01, 2, g[1], 4, paste0("GradLo_F", f), g[1], 0.2),
          par(-1, 0.5, g[2], 4, paste0("GradHi_F", f), g[2], 0.05),
          par(10, 230, knots(f, len), -4, paste0("knot", 1:5, "_F", f)),
          vapply(1:5, function(i) par(-15, 9, if (i == 3) -1 else v[i], if (i == 3) -4 else 2, paste0("Val_", i, "_F", f),
                                      -2, if (i == 3) 0 else 3,
                                      use = if (block > 0 && i <= 3) paste("0 0 0 0 0", block, 1) else "0 0 0 0 0 0 0"), ""))
    }
    # additive block effects on three knot values [P]; prior SD [A]
    block_par = function(f) {
        x = table5[grepl(sprintf("(%d)_BLK", f), parameter, fixed = TRUE), estimate]
        paste(-9, 9, x, x, 1, 6, 5, paste0("# Val_", 1:3, "_F", f, "_block"))
    }

#_____________________________________________________________________________
# Write the SS3 files of one model; start_par: a par file to start from
    write_model = function(dir, set, start_par = NULL) {
        dir.create(dir, recursive = TRUE, showWarnings = FALSE)
        len = copy(comps)[, n := get(set$lengths)]
        full = unique(len[, .(fleet, year, quarter, n_fish)])[, .(length_bin = bins), by = .(fleet, year, quarter, n_fish)]
        full = len[full, on = .(fleet, year, quarter, n_fish, length_bin)][is.na(n), n := 0]
        setorder(full, fleet, year, quarter, length_bin)
        # input sample size: ln(number of fish) [P]; month: middle of the quarter
        comp = full[, .(line = paste(year[1], quarter[1] * 3 - 1, fleet[1], 0, 0, round(log(n_fish[1]), 4),
                                     paste(n, collapse = " "))), by = .(fleet, year, quarter)]$line
        fob = copy(index_fob)[, `:=`(obs = get(set$fob), cv = get(paste0(set$fob, "_cv")))][!is.na(obs)]
        se = function(cv) round(sqrt(log(1 + cv^2)), 4)
        dat = c(
            "#C Atlantic bigeye tuna, rebuilt from public sources; NOT the ICCAT assessment",
            "#C written by case-studies/atl-bet/scripts/02-build-ss3-rebuild.r",
            "1950 #_styr", "2023 #_endyr", "4 #_nseas", "3 3 3 3 #_months_per_seas", "2 #_Nsubseasons",      # [P]
            "1 #_spawn_month", "1 #_Nsexes", "10 #_Nages", "1 #_Nareas", "23 #_Nfleets",
            "#_type timing area units need_catch_mult name",
            paste(rep(c(1, 3), c(22, 1)), rep(c(-1, 7), c(22, 1)), 1, 1, 0, fleet_names),
            "#_year season fleet catch catch_se",
            catch[, paste(year, quarter, fleet, catch_t, 0.01)],       # SE [A]
            "-9999 0 0 0 0",
            "#_fleet units errtype sd_report (0 = numbers, 1 = biomass)",
            paste(1:23, ifelse(1:23 == 11, set$ll_units, 1), 0, 0),
            "#_year month index obs se_log",
            index_ll[year >= if (set$ll_early) 1959 else 1979, paste(year, set$ll_month, 11, index, se(cv))],
            fob[, paste(year, quarter * 3 - 1, 23, obs, se(cv))],
            "-9999 1 1 1 1",
            "0 #_N_discard_fleets", "0 #_use_meanbodywt", "2 #_lbin_method",
            paste(set$pop_bin, "#_binwidth"), "10 #_minimum_size", "230 #_maximum_size",
            "1 #_use_lencomp", "#_mintailcomp addtocomp combine_M_F CompressBins CompError ParmSelect minsamplesize",
            rep(paste(set$tail, set$addtocomp, "0 0 0 0 0.001"), 23),
            paste(length(bins), "#_N_lbins"), paste(bins, collapse = " "),
            "#_year month fleet sex part Nsamp comps", comp,
            paste("-9999", paste(rep(0, 5 + length(bins)), collapse = " ")),
            "0 #_N_agebins", "0 #_MeanSize_at_Age_obs", "1 #_N_environ_variables",
            "#_1 from 1979 on: step in the catchability of the longline index [P]", paste(1979:2023, 1, 1), "-9999 0 0",
            "0 #_N_sizefreq_methods", "0 #_do_tags", "0 #_morphcomp_data", "0 #_use_selectivity_priors", "999")
        writeLines(dat, file.path(dir, "data.ss"))

        mat = c(set$maturity, rep(1, 11 - length(set$maturity)))
        weights = copy(francis)[fleet == 7, weight := set$weight_f7]
        ctl = c(
            "#C Atlantic bigeye tuna, rebuilt from public sources; NOT the ICCAT assessment",
            "0 #_wtatage", "1 #_N_growth_patterns", "1 #_N_platoons",
            "3 #_recr_dist_method: by settlement", "1 #_recr_global_area", "4 #_N_settlement", "0 #_unused",
            "#_GPattern month area age [P]", paste(1, c(1, 4, 7, 10), 1, 0),
            "2 #_N_block_patterns", "1 1 #_blocks per pattern", "2008 2023", "2009 2023",                      # [P]
            "1 #_time-vary parm bound check", "1 1 1 1 1 #_autogen: read all",
            "6 #_natM_type: Lorenzen, mean over an age range", "4 10 #_ages",                                 # [P]
            "2 #_GrowthModel: Richards", "1 #_Age_L1", "999 #_Age_L2",                                        # [P]; Age_L1 [A]
            "-999 #_exponential decay", "0 #_placeholder", "0 #_SD_add_to_LAA", "0 #_CV_pattern",
            "3 #_maturity: vector by age", paste(paste(mat, collapse = " "), "#_ages 0-10"),
            "1 #_first mature age", "1 #_fecundity: proportional to weight", "0 #_hermaphroditism", "1 #_parameter offset",
            par(0.05, 1, set$m, -3, "NatM, mean of ages 4-10"),
            par(10, 90, 57.6, -3, "L at age 1"), par(100, 260, 178.6, -3, "L-infinity"), par(0.05, 1, 0.42, -3, "K"),  # [P]
            par(-10, 10, 0.00034, -3, "Richards"), par(0.01, 0.5, 0.1, -3, "CV young"), par(0.01, 0.5, 0.067, -3, "CV old"), # [P]
            par(0, 1, 2.396e-5, -3, "Wtlen a"), par(1, 4, 2.9774, -3, "Wtlen b"),                             # [P]
            par(1, 200, 100, -3, "Mat50 (not used)"), par(-3, 3, -0.25, -3, "Mat slope (not used)"),
            par(0, 3, 1, -3, "Eggs a"), par(0, 3, 0, -3, "Eggs b"),
            par(-4, 4, 0, -3, "RecrDist_month_1"), par(-4, 4, 0.4, 2, "RecrDist_month_4"),                    # [P]
            par(-4, 4, 0.12, 2, "RecrDist_month_7"), par(-4, 4, -0.4, 2, "RecrDist_month_10"),
            par(0, 2, 1, -3, "Cohort growth deviation"), par(0.000001, 0.999999, 0.5, -3, "Fraction female"),
            "0 0 0 0 0 0 0 0 0 0 #_seasonal effects",
            "3 #_Beverton-Holt", "0 #_use steepness in initial equilibrium", "0 #_not used",
            par(8, 14, 10.73, 1, "ln R0"), par(0.2, 1, set$h, -3, "steepness"),                               # [P]
            par(0, 2, 0.4, -3, "sigma R"), par(-5, 5, 0, -4, "regime"), par(0, 0, 0, -4, "autocorrelation"),  # [P]
            "1 #_do_recdev", "1974 #_first main", "2022 #_last main", "3 #_phase",                            # [P]
            "1 #_advanced options", "0 #_no early deviations", "-4 #_early phase",
            "0 #_forecast phase", "1 #_lambda", paste(set$bias, "#_bias adjustment"),
            "0 #_period of cycles", "-5 #_min recdev", "5 #_max recdev", "0 #_read recdevs",
            "0.3 #_F ballpark", "-1999 #_F ballpark year", "3 #_F method", "4 #_max F", "5 #_tuning iterations",      # [A]
            "#_fleet link link_info extra_se biasadj float",
            "11 1 0 0 0 0 #_joint longline index", "23 1 0 0 0 1 #_index on floating objects", "-9999 0 0 0 0 0",
            par(-20, 5, -8.14, 1, "LnQ_LL_Japan_TRO", use = "101 0 0 0 0 0 0"),                               # [P]
            par(-25, 25, -8, -1, "LnQ_FOB (analytic)"), "-2 2 -0.07 0 99 0 1 #_LnQ, effect of the 1979 step", # [P]
            "#_size selectivity: pattern 24 double normal, 27 spline, 1 logistic, 5 like another fleet",
            vapply(1:23, function(f) if (f %in% f_spline) "27 0 0 5" else if (f %in% f_dn) "24 0 0 0" else
                if (f %in% f_logistic) "1 0 0 0" else if (f == 21) "5 0 0 18" else "5 0 0 4", ""),           # [P]
            "#_age selectivity", rep("0 0 0 0", 23),
            unlist(lapply(1:23, function(f) {
                if (f %in% f_spline) spline(f, full, block = c("3" = 1, "6" = 2)[as.character(f)] |> (\(b) if (is.na(b)) 0 else b)())
                else if (f %in% f_dn) double_normal(f, set)
                else if (f %in% f_logistic) logistic(f)
                else rep(par(-1, 60, -1, -3, "mirror"), 2)
            })),
            block_par(3), block_par(6),
            unlist(lapply(seq_along(set$walk), function(i) c(
                paste(0.0001, 10, set$walk_se[i], 0.5, 0.5, 0, -5, "# SE of the walk:", set$walk[i]),
                "-0.99 0.99 0 0 0.5 0 -6 # autocorrelation"))),
            "0 #_2D_AR1", "0 #_tags",
            paste(4, weights$fleet, round(weights$weight, 4), "#_Francis weight"), "-9999 1 0",               # [D]
            "1 #_maxlambdaphase", "1 #_sd_offset", "1 11 1 10 1 #_longline index", "-9999 1 1 1 1",           # [P]
            "0 #_extra SD reporting", "999")
        writeLines(ctl, file.path(dir, "control.ss"))
        if (!is.null(start_par)) {
            # a par file also holds the fixed parameters: without this SS3 would use its M and steepness
            par = readLines(start_par)
            par[match("# MGparm[1]:", par) + 1L] = format(set$m)
            par[match("# SR_parm[2]:", par) + 1L] = format(set$h)
            writeLines(par, file.path(dir, "ss3.par"))
        }
        writeLines(c("data.ss", "control.ss", paste(as.integer(!is.null(start_par)), "#_init values from par file"),
            "1 #_detail", "1 #_report detail",
            "0 #_checkup", "0 #_parmtrace", "0 #_cumreport", "0 #_prior_like", "1 #_soft_bounds", "1 #_N_bootstraps",
            "10 #_last_estimation_phase", "0 #_MCMC burn", "1 #_MCMC thin", paste(set$jitter, "#_jitter"), "-1 #_minyr_sdreport",
            "2024 #_maxyr_sdreport", "0 #_N_STD_yrs", "1e-04 #_convergence", "0 #_retro_yr", "1 #_min_age_summary_bio",
            "2 #_depl_basis", "1 #_depl_denom_frac", "4 #_SPR_basis",
            "1 #_F units: catch in weight / summary biomass",          # [P] P151 p. 24, Figure 12
            "2 #_F basis: F/FMSY", "0 #_MCMC output", "0 #_ALK tolerance", paste(set$seed, "#_seed"), "3.30"),
            file.path(dir, "starter.ss"))
        # one forecast year, only to report SSB at the start of 2024
        writeLines(c("1", "2", "0.4", "0.4", "0 0 0 0 0 0 0 0 0 0", "1", "2", "1", "1", "0 0 0 0 0 0", "0", "0",
            "0.001", "0.0001", "1", "2", "1", "0", "1", "0", "2024", "0", "0", "2023", "2023", "1", "2",
            "-9999 -1", "-9999 -1", "-9999 -1", "2", "-9999 1 1 0", "999"), file.path(dir, "forecast.ss"))
        invisible(dir)
    }

    run_model = function(dir, set, hess, start_par = NULL) {
        if (!rerun && file.exists(file.path(dir, "Report.sso"))) return(invisible(dir))
        write_model(dir, set, start_par)
        r4ss::run(dir, exe = exe, extras = if (hess) "" else "-nohess", skipfinished = FALSE, verbose = FALSE)
        if (!file.exists(file.path(dir, "Report.sso"))) stop("SS3 did not finish in ", dir, call. = FALSE)
        invisible(dir)
    }

#_____________________________________________________________________________
# Models and sensitivities
    with_set = function(...) utils::modifyList(ref_set, list(...))
    sens = list(
        # runs of P151 Table 1; Francis weights stay those of the reference case
        "M 0.22"                          = with_set(m = 0.22),
        "M 0.26"                          = with_set(m = 0.26),
        "M 0.40"                          = with_set(m = 0.40),
        "M 0.48"                          = with_set(m = 0.48),
        "steepness 0.7"                   = with_set(h = 0.7),
        "steepness 0.9"                   = with_set(h = 0.9),
        "purse seine index"               = with_set(fob = "ps_fob"),
        # settings that are not printed, or are in conflict
        "longline index in month 1"       = with_set(ll_month = 1),
        "longline index in weight"        = with_set(ll_units = 1),
        "tail compression off"            = with_set(tail = -1),
        "constant 0.001 in compositions"  = with_set(addtocomp = 1e-3),
        "population bins 4 cm"            = with_set(pop_bin = 4),
        "random walk in peak and slope"   = with_set(walk = c("peak", "descend"), walk_se = c(3, 0.3)),
        "corrected lengths"               = with_set(lengths = "n_corrected"))
    n_jitter = 8L
    sens = c(sens, setNames(lapply(seq_len(n_jitter), function(i) with_set(jitter = 0.1, seed = i)),
                            sprintf("jitter %02d", seq_len(n_jitter))))
    dirs = c("00-rebuild" = file.path(dir_ss3, "00-rebuild"),
             setNames(file.path(dir_tmp, gsub("[^a-z0-9]+", "-", tolower(names(sens)))), names(sens)))
    sets = c(list("00-rebuild" = ref_set), sens)
    jobs = names(sets)
    run_model(dirs[["00-rebuild"]], ref_set, hess = TRUE)
    # the sensitivities start from the estimates of the reference case
    ref_par = file.path(dirs[["00-rebuild"]], "ss3.par")
    out = parallel::mclapply(names(sens), function(j) try(run_model(dirs[[j]], sets[[j]], hess = FALSE, start_par = ref_par)),
                             mc.cores = cores, mc.preschedule = FALSE)
    bad = vapply(out, inherits, NA, "try-error")
    if (any(bad)) stop(paste(names(sens)[bad], out[bad], collapse = "\n"))

#_____________________________________________________________________________
# Printed results by year, with the misplaced rows of P151 Table 6 put right (README, "Targets")
    table6 = fread(file.path(dir_ref, "reports", "results-scrs151-table6.csv"))
    printed_series = table6[, .(year, ssb = ssb_t, ssb_se = ssb_se,
                                f_fmsy = c(f_ratio_as_printed[1:62], 0.840, 0.776, f_ratio_as_printed[63:72]),  # 2012-13: P151 Figure 12
                                recruits = c(recruits_1000[3:62], NA, NA, recruits_1000[63:74]))]

#_____________________________________________________________________________
# Results
    get_res = function(j) {
        r = SS_output(dirs[[j]], covar = j == "00-rebuild", verbose = FALSE, printstats = FALSE)
        dq = as.data.table(r$derived_quants)[, .(Label, Value, StdDev = as.numeric(StdDev))]
        v = function(l) dq[match(l, Label), Value]
        s = function(l) dq[match(l, Label), StdDev]
        p = as.data.table(r$parameters)
        # the run used the M and steepness asked for
        stopifnot(isTRUE(all.equal(p[grepl("^NatM", Label), Value], sets[[j]]$m)),
                  isTRUE(all.equal(p[Label == "SR_BH_steep", Value], sets[[j]]$h)))
        lk = r$likelihoods_used
        yrs = 1950:2023
        # nll: the minimised value, from the par file. The report written after a Hessian has slightly
        # other weights at age (same estimates; 2.9 units, SSB0 0.05%), so its total is not comparable
        nll = as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", readLines(file.path(dirs[[j]], "ss3.par"), n = 1L)))
        list(summary = data.table(model = j, nll = nll, nll_report = lk["TOTAL", "values"], survey = lk["Survey", "values"],
                                  length = lk["Length_comp", "values"], recruitment = lk["Recruitment", "values"],
                                  priors = lk["Parm_priors", "values"], gradient = r$maximum_gradient_component,
                                  ln_r0 = p[Label == "SR_LN(R0)", Value], ln_r0_se = p[Label == "SR_LN(R0)", as.numeric(Parm_StDev)],
                                  ssb0 = v("SSB_Virgin"), ssb0_se = s("SSB_Virgin"), ssb2023 = v("SSB_2023"),
                                  ssb2023_se = s("SSB_2023"), ssb_msy = v("SSB_MSY"), f_fmsy = v("F_2023"),
                                  f_fmsy_se = s("F_2023"), msy = v("Dead_Catch_MSY"), msy_se = s("Dead_Catch_MSY")),
             series = data.table(model = j, year = yrs, ssb = v(paste0("SSB_", yrs)), ssb_se = s(paste0("SSB_", yrs)),
                                 ssb_msy = v("SSB_MSY"), f_fmsy = v(paste0("F_", yrs)), recruits = v(paste0("Recr_", yrs))),
             recdevs = p[grepl("RecrDev_[0-9]{4}$", Label), .(model = j, year = as.integer(sub(".*_", "", Label)),
                                                             dev = Value, se = as.numeric(Parm_StDev))],
             selex = as.data.table(r$sizeselex)[Factor == "Lsel" & Yr %in% c(1990, 2007, 2023) & Fleet <= 22][, model := j],
             cpue = as.data.table(r$cpue)[, .(model = j, fleet = Fleet, name = Fleet_name, year = Yr, season = Seas, obs = Obs,
                                              exp = Exp, se = SE_input)],
             lendbase = as.data.table(r$lendbase)[, .(obs = sum(Obs * Nsamp_adj) / sum(Nsamp_adj),
                                                      exp = sum(Exp * Nsamp_adj) / sum(Nsamp_adj)),
                                                  by = .(fleet = Fleet, bin = Bin)][, model := j],
             par = p[Phase > 0 & !grepl("RecrDev", Label), .(model = j, label = Label, value = Value,
                                                             se = as.numeric(Parm_StDev), min = Min, max = Max)])
    }
    res = parallel::mclapply(jobs, get_res, mc.cores = cores)
    bad = vapply(res, inherits, NA, "try-error")
    if (any(bad)) stop("reading results failed: ", paste(jobs[bad], collapse = "; "), "\n", res[bad][[1]])
    cache = lapply(setNames(nm = names(res[[1]])), function(k) rbindlist(lapply(res, `[[`, k), fill = TRUE))
    cache$printed_series = printed_series
    cache$settings = sets
    cache$session = list(r4ss = as.character(packageVersion("r4ss")), r = R.version.string, ss3 = "3.30.23.1")
    saveRDS(cache, file.path(dir_cache, "atl-bet-ss3-rebuild-cache.rds"))
    print(cache$summary, digits = 5)
    stopifnot(cache$summary[model == "00-rebuild", gradient] < 1e-3)
