# Nicholas Ducharme-Barth
# 2026/12/25
# Atlantic bigeye tuna: data, settings, and the functions that write and run the SS3 models of
# 02-build-ss3-rebuild.r and 03-build-ss3-bridge.r. The models are rebuilt from public sources; they are
# NOT the ICCAT assessment.
#
# Settings are marked in the code: [P] printed in SCRS/2025/151 (P151) or the meeting reports, [D] derived from
# printed numbers, [T] tuned to printed results, [A] assumption. README.md gives the pages, reasons and effects.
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
    for (d in c(dir_ss3, dir_cache)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
    rerun = Sys.getenv("ATL_BET_RERUN") %in% c("true", "par")            # "par": from the model's own par file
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
        seed     = -1,
        # changed in the bridge to opal only (03-build-ss3-bridge.r)
        split    = FALSE,                    # TRUE: selectivity that changes over time as separate fleets
        dn_all   = FALSE,                    # TRUE: double normals instead of cubic splines
        quarters = FALSE,                    # TRUE: each quarter is a time step with its own recruitment
        growth_from_0 = FALSE,               # TRUE: Richards curve from age 0, without SS3's linear part
        pop_range = c(10, 230),              # [A] cm
        drop_no_catch = FALSE,               # TRUE: without length samples of quarters in which the fleet has no catch
        index_start = FALSE,                 # TRUE (quarters only): index and lengths at the start of the step
        short_season = 0,                    # months (quarters only); > 0: all catch in a first season of this length
        sel_age  = FALSE,                    # TRUE: selectivity by age (same forms) instead of by length
        crash_lambda = 1                     # weight of SS3's penalty on catches above the harvest rate cap
    )
    # Fleets split in time (P151): the later part becomes a fleet of its own, 23-25
    split_fleets = data.table(fleet = 23:25, parent = c(3L, 6L, 8L), from = c(2008L, 2009L, 2013L))
    # Quarters as time steps: step 1 is the first quarter of 1950, age in quarters
    step_of = function(year, quarter) (year - 1950L) * 4L + quarter
    # SD of the quarterly deviations [D]: four independent quarters give a year's recruitment the CV that
    # sigma R = 0.4 gives it in the assessment
    sigma_quarter = round(sqrt(log(1 + 4 * (exp(0.4^2) - 1))), 3)

#_____________________________________________________________________________
# Pieces of the SS3 files
    # parameter line: SD > 0 adds a normal prior; use = columns 8-14
    par = function(lo, hi, init, phase, name, prior = 0, sd = 0, use = "0 0 0 0 0 0 0") {
        if (sd > 0) paste(lo, hi, init, prior, sd, 6, phase, use, "#", name)
        else paste(lo, hi, init, 0, 99, 0, phase, use, "#", name)
    }
    printed = function(fleet) table5[grepl(sprintf("(%d)", fleet), parameter, fixed = TRUE) & !grepl("BLK|LnQ", parameter)]

    # A level at the first or last bin that is not estimated: SS3's -999 (the curve is not scaled to it) or, in the
    # bridge, a value next to 0, because opal always scales the curve to its end levels
    end_level = function(set, name) if (set$dn_all) par(-20, 9, -15, -4, name) else par(-999, 9, -999, -4, name)

    # Double normal. Priors where P151 Table 5 has them: mean = the printed
    # estimate, SD = 10% of it (as in Table 12 of the 2021 report) [D]
    double_normal = function(f, set, parent = f) {
        p = printed(parent)
        one = function(key, label, lo, hi, phase) {
            x = p[grepl(key, parameter)]
            walk = match(label, set$walk)
            par(lo, hi, x$estimate, phase, paste0(label, "_F", f), prior = x$estimate,
                sd = if (x$prior == "Normal") round(0.1 * abs(x$estimate), 4) else 0,
                use = if (f == 8 && !set$split && !is.na(walk)) "0 3 2013 2023 5 0 0" else "0 0 0 0 0 0 0")
        }
        c(one("peak", "peak", 25, 190, 2), one("top_logit", "top", -20, 4, 3),
          one("ascend", "ascend", -1, 10, 3), one("descend", "descend", -1, 12, 4),
          end_level(set, "start"), end_level(set, "end"))
    }
    # double normal in place of a spline [A]: starts at the most common length; the right end is estimated,
    # because the splines are flat and above 0 there
    double_normal_free = function(f, len, set) {
        x = len[fleet == f, .(w = sum(n / n_fish * log(n_fish))), keyby = length_bin]
        c(par(25, 190, x[which.max(w), length_bin] + 2, 2, paste0("peak_F", f)), par(-20, 4, -4, 3, paste0("top_F", f), -4, 2),
          par(-1, 10, 5, 3, paste0("ascend_F", f)), par(-1, 12, 6, 4, paste0("descend_F", f)),
          end_level(set, "start"), par(-9, 9, -2, 4, paste0("end_F", f), -2, 2))
    }
    # selectivity by age, in quarters [A]: starts from the mean length of the samples
    double_normal_age = function(f, len, set) {
        x = len[fleet == f, .(w = sum(n / n_fish * log(n_fish))), keyby = length_bin]
        peak = age_at(x[, sum(w * (length_bin + 2)) / sum(w)])
        c(par(1, 40, peak, 2, paste0("Age_peak_F", f)), par(-20, 4, -8, -3, paste0("Age_top_F", f)),
          par(-1, 8, 2, 3, paste0("Age_ascend_F", f)), par(-1, 8, 3, 4, paste0("Age_descend_F", f)),
          end_level(set, "start"), par(-9, 9, -2, 4, paste0("Age_end_F", f), -2, 2))
    }
    logistic_age = function(f) c(par(1, 40, 14, 2, paste0("Age_L50_F", f)), par(0.1, 30, 4, 3, paste0("Age_width_F", f)))
    # growth: Richards curve through 57.6 cm at age 1 [P], and its value at age 0
    richards = function(age) {
        b = 0.00034; linf = 178.6
        (linf^b + (57.6^b - linf^b) * exp(-0.42 * (age - 1)))^(1 / b)
    }
    age_at = function(len) round(min(40, max(2, 4 * uniroot(function(a) richards(a) - len, c(-1, 30))$root)), 1)   # in quarters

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
    spline = function(f, len, block = 0, parent = f) {
        g = if (parent == 5) c(0.3, -0.05) else printed(parent)[grepl("Grad", parameter), estimate]
        v = start_value(parent)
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

    # all selectivity lines of the control file
    selectivity = function(set, parent, full) {
        nf = length(parent)
        if (set$sel_age) {
            is_log = parent %in% f_logistic
            return(c("#_size selectivity", rep("0 0 0 0", nf + 1), "#_age selectivity: 20 double normal, 12 logistic, 15 like another fleet",
                ifelse(parent == 21, "15 0 0 18", ifelse(is_log, "12 0 0 0", "20 0 0 0")), "15 0 0 4",
                unlist(lapply(setdiff(seq_len(nf), 21), function(f) if (is_log[f]) logistic_age(f) else double_normal_age(f, full, set)))))
        }
        is_spline = parent %in% f_spline & !set$dn_all
        is_free = parent %in% f_spline & set$dn_all
        c("#_size selectivity: pattern 24 double normal, 27 spline, 1 logistic, 5 like another fleet",
          vapply(seq_len(nf + 1), function(f) if (f > nf) "5 0 0 4" else if (is_spline[f]) "27 0 0 5" else
              if (parent[f] %in% f_logistic) "1 0 0 0" else if (f == 21) "5 0 0 18" else "24 0 0 0", ""),      # [P]
          "#_age selectivity", rep("0 0 0 0", nf + 1),
          unlist(lapply(seq_len(nf + 1), function(f) {
              if (f > nf || f == 21) rep(par(-1, 60, -1, -3, "mirror"), 2)
              else if (is_spline[f]) spline(f, full, block = if (set$split) 0 else c("3" = 1, "6" = 2)[as.character(f)] |> (\(b) if (is.na(b)) 0 else b)(), parent = parent[f])
              else if (is_free[f]) double_normal_free(f, full, set)
              else if (parent[f] %in% f_dn) double_normal(f, set, parent[f])
              else logistic(f)
          })),
          if (!set$split) c(block_par(3), block_par(6),
              unlist(lapply(seq_along(set$walk), function(i) c(
                  paste(0.0001, 10, set$walk_se[i], 0.5, 0.5, 0, -5, "# SE of the walk:", set$walk[i]),
                  "-0.99 0.99 0 0 0.5 0 -6 # autocorrelation")))))
    }

    # M per year by age in quarters (0-43), from the report of the rebuilt model; mean over the birth quarters,
    # which differ slightly at the same age
    m_by_quarter = function() {
        r = SS_output(file.path(dir_ss3, "00-rebuild"), covar = FALSE, verbose = FALSE, printstats = FALSE)
        x = as.data.table(r$endgrowth)[, .(m = mean(M)), keyby = .(age = round(4 * Real_Age))]
        stopifnot(all(0:43 %in% x$age))
        x[match(0:43, age), m]
    }

#_____________________________________________________________________________
# Write the SS3 files of one model; start_par: a par file to start from
    write_model = function(dir, set, start_par = NULL) {
        dir.create(dir, recursive = TRUE, showWarnings = FALSE)
        len = copy(comps)[, n := get(set$lengths)]
        if (set$drop_no_catch) len = len[catch[catch_t > 0, .(fleet, year, quarter)], on = .(fleet, year, quarter), nomatch = NULL]
        full = unique(len[, .(fleet, year, quarter, n_fish)])[, .(length_bin = bins), by = .(fleet, year, quarter, n_fish)]
        full = len[full, on = .(fleet, year, quarter, n_fish, length_bin)][is.na(n), n := 0]
        ctc = copy(catch)
        if (set$split) for (i in seq_len(nrow(split_fleets))) {
            full[fleet == split_fleets$parent[i] & year >= split_fleets$from[i], fleet := split_fleets$fleet[i]]
            ctc[fleet == split_fleets$parent[i] & year >= split_fleets$from[i], fleet := split_fleets$fleet[i]]
        }
        parent = c(1:22, if (set$split) split_fleets$parent)            # selectivity form and weight of each fleet
        nf = length(parent)                                            # the last fleet, nf + 1, is the buoy index
        fleet_names = c(fleet_names[1:22], if (set$split) paste0(fleet_names[split_fleets$parent], "_late"), fleet_names[23])
        setorder(ctc, fleet, year, quarter)
        setorder(full, fleet, year, quarter, length_bin)
        Q = set$quarters
        pulse = set$short_season > 0
        stopifnot(Q || !(pulse || set$index_start || set$sel_age || set$growth_from_0), set$split || !Q)
        # time of an observation: year and month, or (quarters) step and month 7, its middle, or 1, its start
        when = function(year, quarter, month) if (Q) paste(step_of(year, quarter), if (set$index_start) 1 else 7) else paste(year, month)
        # input sample size: ln(number of fish) [P]; month: middle of the quarter
        comp = full[, .(line = paste(when(year[1], quarter[1], quarter[1] * 3 - 1), fleet[1], 0, 0, round(log(n_fish[1]), 4),
                                     paste(n, collapse = " "))), by = .(fleet, year, quarter)]$line
        fob = copy(index_fob)[, `:=`(obs = get(set$fob), cv = get(paste0(set$fob, "_cv")))][!is.na(obs)]
        se = function(cv) round(sqrt(log(1 + cv^2)), 4)
        dat = c(
            "#C Atlantic bigeye tuna, rebuilt from public sources; NOT the ICCAT assessment",
            "#C written by case-studies/atl-bet/scripts/02-build-ss3-rebuild.r",
            if (!Q) c("1950 #_styr", "2023 #_endyr", "4 #_nseas", "3 3 3 3 #_months_per_seas")               # [P]
            else c("1 #_styr", "296 #_endyr", if (pulse) c("2 #_nseas", paste(set$short_season, 12 - set$short_season, "#_months_per_seas"))
                   else c("1 #_nseas", "12 #_months_per_seas")),
            "2 #_Nsubseasons",
            "1 #_spawn_month", "1 #_Nsexes", paste(if (Q) 43 else 10, "#_Nages"), "1 #_Nareas", paste(nf + 1, "#_Nfleets"),
            "#_type timing area units need_catch_mult name",
            paste(rep(c(1, 3), c(nf, 1)), rep(c(-1, 7), c(nf, 1)), 1, 1, 0, fleet_names),
            "#_year season fleet catch catch_se",
            if (Q) ctc[, paste(step_of(year, quarter), 1, fleet, catch_t, 0.01)] else
                ctc[, paste(year, quarter, fleet, catch_t, 0.01)],     # SE [A]
            "-9999 0 0 0 0",
            "#_fleet units errtype sd_report (0 = numbers, 1 = biomass)",
            paste(seq_len(nf + 1), ifelse(seq_len(nf + 1) == 11, set$ll_units, 1), 0, 0),
            "#_year month index obs se_log",
            index_ll[year >= if (set$ll_early) 1959 else 1979, paste(if (Q) paste(step_of(year, 3L), 1) else paste(year, set$ll_month), 11, index, se(cv))],
            fob[, paste(when(year, quarter, quarter * 3 - 1), nf + 1, obs, se(cv))],
            "-9999 1 1 1 1",
            "0 #_N_discard_fleets", "0 #_use_meanbodywt", "2 #_lbin_method",
            paste(set$pop_bin, "#_binwidth"), paste(set$pop_range, c("#_minimum_size", "#_maximum_size")),
            "1 #_use_lencomp", "#_mintailcomp addtocomp combine_M_F CompressBins CompError ParmSelect minsamplesize",
            rep(paste(set$tail, set$addtocomp, "0 0 0 0 0.001"), nf + 1),
            paste(length(bins), "#_N_lbins"), paste(bins, collapse = " "),
            "#_year month fleet sex part Nsamp comps", comp,
            paste("-9999", paste(rep(0, 5 + length(bins)), collapse = " ")),
            "0 #_N_agebins", "0 #_MeanSize_at_Age_obs", "1 #_N_environ_variables",
            "#_1 from 1979 on: step in the catchability of the longline index [P]", paste(if (Q) step_of(1979L, 1L):296 else 1979:2023, 1, 1), "-9999 0 0",
            "0 #_N_sizefreq_methods", "0 #_do_tags", "0 #_morphcomp_data", "0 #_use_selectivity_priors", "999")
        writeLines(dat, file.path(dir, "data.ss"))

        mat = c(set$maturity, rep(1, 11 - length(set$maturity)))
        weights = copy(francis)[fleet == 7, weight := set$weight_f7]
        if (set$split) weights = rbind(weights, copy(weights)[match(split_fleets$parent, fleet)][, fleet := split_fleets$fleet])
        if (Q) {
            # by age in quarters. M: the rebuilt model's, by real age. Maturity: its annual ages change on 1 January
            # for all birth quarters, so a fish of real age x is of annual age ceiling(x) when SSB is reckoned
            m_q = m_by_quarter()
            mat = mat[ceiling((0:43) / 4) + 1L]
            mat[is.na(mat)] = 1
        }
        ctl = c(
            "#C Atlantic bigeye tuna, rebuilt from public sources; NOT the ICCAT assessment",
            "0 #_wtatage", "1 #_N_growth_patterns", "1 #_N_platoons",
            if (!Q) c("3 #_recr_dist_method: by settlement", "1 #_recr_global_area", "4 #_N_settlement", "0 #_unused",
                      "#_GPattern month area age [P]", paste(1, c(1, 4, 7, 10), 1, 0)) else
                c("4 #_recr_dist_method", "1 #_recr_global_area", "1 #_N_settlement", "0 #_unused", "1 1 1 0 #_GPattern month area age"),
            if (!set$split) c("2 #_N_block_patterns", "1 1 #_blocks per pattern", "2008 2023", "2009 2023")    # [P]
            else "0 #_N_block_patterns",
            "1 #_time-vary parm bound check", "1 1 1 1 1 #_autogen: read all",
            if (!Q) c("6 #_natM_type: Lorenzen, mean over an age range", "4 10 #_ages")                        # [P]
            else c("3 #_natM_type: vector by age", paste(round(m_q / 4, 6), collapse = " ")),
            "2 #_GrowthModel: Richards", paste(if (set$growth_from_0) 0 else if (Q) 4 else 1, "#_Age_L1"), "999 #_Age_L2",                                        # [P]; Age_L1 [A]
            "-999 #_exponential decay", "0 #_placeholder", "0 #_SD_add_to_LAA", "0 #_CV_pattern",
            "3 #_maturity: vector by age", paste(paste(mat, collapse = " "), "#_ages 0-10"),
            "1 #_first mature age", "1 #_fecundity: proportional to weight", "0 #_hermaphroditism", "1 #_parameter offset",
            if (!Q) par(0.05, 1, set$m, -3, "NatM, mean of ages 4-10"),
            par(10, 90, if (set$growth_from_0) round(richards(0), 4) else 57.6, -3, if (set$growth_from_0) "L at age 0" else "L at age 1"), par(100, 260, 178.6, -3, "L-infinity"), par(0.05, 1, if (Q) 0.42 / 4 else 0.42, -3, "K"),  # [P]
            par(-10, 10, 0.00034, -3, "Richards"), par(0.01, 0.5, 0.1, -3, "CV young"), par(0.01, 0.5, 0.067, -3, "CV old"), # [P]
            par(0, 1, 2.396e-5, -3, "Wtlen a"), par(1, 4, 2.9774, -3, "Wtlen b"),                             # [P]
            par(1, 200, 100, -3, "Mat50 (not used)"), par(-3, 3, -0.25, -3, "Mat slope (not used)"),
            par(0, 3, 1, -3, "Eggs a"), par(0, 3, 0, -3, "Eggs b"),
            if (!Q) c(par(-4, 4, 0, -3, "RecrDist_month_1"), par(-4, 4, 0.4, 2, "RecrDist_month_4"),          # [P]
                      par(-4, 4, 0.12, 2, "RecrDist_month_7"), par(-4, 4, -0.4, 2, "RecrDist_month_10")),
            par(0, 2, 1, -3, "Cohort growth deviation"), par(0.000001, 0.999999, 0.5, -3, "Fraction female"),
            "0 0 0 0 0 0 0 0 0 0 #_seasonal effects",
            "3 #_Beverton-Holt", "0 #_use steepness in initial equilibrium", "0 #_not used",
            if (Q) par(6, 13, 9.4, 1, "ln R0") else par(8, 14, 10.73, 1, "ln R0"), par(0.2, 1, set$h, -3, "steepness"),                               # [P]
            par(0, 2, if (Q) sigma_quarter else 0.4, -3, "sigma R"), par(-5, 5, 0, -4, "regime"), par(0, 0, 0, -4, "autocorrelation"),  # [P]
            if (Q) c("2 #_do_recdev: need not sum to zero", paste(step_of(1974L, 1L), "#_first main"), paste(step_of(2022L, 4L), "#_last main")) else
                c("1 #_do_recdev", "1974 #_first main", "2022 #_last main"), "3 #_phase",                     # [P]
            "1 #_advanced options", "0 #_no early deviations", "-4 #_early phase",
            "0 #_forecast phase", "1 #_lambda", paste(set$bias, "#_bias adjustment"),
            "0 #_period of cycles", "-5 #_min recdev", "5 #_max recdev", "0 #_read recdevs",
            "0.3 #_F ballpark", "-1999 #_F ballpark year", # [A]; a pulse at the start of the step is SS3's Pope approximation in the short season
            if (pulse) c("1 #_F method: Pope", "0.95 #_max harvest rate") else c("3 #_F method", "4 #_max F", "5 #_tuning iterations"),
            "#_fleet link link_info extra_se biasadj float",
            "11 1 0 0 0 0 #_joint longline index", paste(nf + 1, "1 0 0 0 1 #_index on floating objects"), "-9999 0 0 0 0 0",
            par(-20, 5, -8.14, 1, "LnQ_LL_Japan_TRO", use = "101 0 0 0 0 0 0"),                               # [P]
            par(-25, 25, -8, -1, "LnQ_FOB (analytic)"), "-2 2 -0.07 0 99 0 1 #_LnQ, effect of the 1979 step", # [P]
            selectivity(set, parent, full),
            "0 #_2D_AR1", "0 #_tags",
            paste(4, weights$fleet, round(weights$weight, 4), "#_Francis weight"), "-9999 1 0",               # [D]
            "1 #_maxlambdaphase", "1 #_sd_offset", "1 11 1 10 1 #_longline index",                             # [P]
            if (set$crash_lambda != 1) paste("13 1 1", set$crash_lambda, "1 #_crash penalty"), "-9999 1 1 1 1",
            "0 #_extra SD reporting", "999")
        writeLines(ctl, file.path(dir, "control.ss"))
        if (!is.null(start_par)) {
            # a par file also holds the fixed parameters: without this SS3 would use its M, growth and steepness
            par = readLines(start_par)
            mg = ctl[(grep("#_parameter offset", ctl) + 1L):(grep("#_Beverton-Holt", ctl) - 1L)]          # M and growth
            mg = strsplit(mg[!grepl("#_", mg)], " ")
            fixed = which(vapply(mg, function(x) as.numeric(x[7]) < 0, NA))
            at = match(sprintf("# MGparm[%d]:", fixed), par)
            stopifnot(!anyNA(at))
            par[at + 1L] = vapply(mg[fixed], `[`, "", 3L)
            par[match("# SR_parm[2]:", par) + 1L] = format(set$h)
            if (set$dn_all) {                                          # fixed selectivity parameters
                sel = strsplit(grep("^-?[0-9.]+ .* # ", selectivity(set, parent, full), value = TRUE), " ")
                fixed = which(vapply(sel, function(x) as.numeric(x[7]) < 0, NA))
                at = match(sprintf("# selparm[%d]:", fixed), par)
                stopifnot(!anyNA(at), is.na(match(sprintf("# selparm[%d]:", length(sel) + 1L), par)))
                par[at + 1L] = vapply(sel[fixed], `[`, "", 3L)
            }
            writeLines(par, file.path(dir, "ss3.par"))
        }
        writeLines(c("data.ss", "control.ss", paste(as.integer(!is.null(start_par)), "#_init values from par file"),
            "1 #_detail", "1 #_report detail",
            "0 #_checkup", "0 #_parmtrace", "0 #_cumreport", "0 #_prior_like", "1 #_soft_bounds", "1 #_N_bootstraps",
            "10 #_last_estimation_phase", "0 #_MCMC burn", "1 #_MCMC thin", paste(set$jitter, "#_jitter"), paste(set$sd_year %||% -1, "#_minyr_sdreport"),
            paste(set$sd_year %||% if (Q) 297 else 2024, "#_maxyr_sdreport"), "0 #_N_STD_yrs", "1e-04 #_convergence", "0 #_retro_yr", "1 #_min_age_summary_bio",
            "2 #_depl_basis", "1 #_depl_denom_frac", "4 #_SPR_basis",
            "1 #_F units: catch in weight / summary biomass",          # [P] P151 p. 24, Figure 12
            "2 #_F basis: F/FMSY", "0 #_MCMC output", "0 #_ALK tolerance", paste(set$seed, "#_seed"), "3.30"),
            file.path(dir, "starter.ss"))
        # one forecast year, only to report SSB at the start of 2024
        writeLines(c("1", "2", "0.4", "0.4", "0 0 0 0 0 0 0 0 0 0", "1", "2", "1", "1", "0 0 0 0 0 0", "0", "0",
            "0.001", "0.0001", "1", "2", "1", "0", "1", "0", if (Q) "297" else "2024", "0", "0", if (Q) c("296", "296") else c("2023", "2023"), "1", "2",
            "-9999 -1", "-9999 -1", "-9999 -1", "2", "-9999 1 1 0", "999"), file.path(dir, "forecast.ss"))
        invisible(dir)
    }

    # A finished model is skipped. A model with estimates but without the standard errors asked for (e.g. stopped during
    # the Hessian) continues from its own par file; its starter file is then set back to start from the control file
    # With restore, a run from another par file does the same at its end. A run stopped earlier continues after its last
    # finished phase (SS3 writes ss3.p01, ss3.p02, ...). Runs from estimates start in the last phase, without jitter.
    # The buffer sizes (-cbs, -gbs) keep SS3's temporary files in memory: 15% faster with four runs at once, same result
    last_phase = 5L
    run_model = function(dir, set, hess, start_par = NULL, restore = FALSE) {
        has = function(f) file.exists(file.path(dir, f))
        if (!rerun && has("Report.sso") && (!hess || has("ss3.std"))) return(invisible(dir))
        resume = Sys.getenv("ATL_BET_RERUN") != "true" && is.null(start_par) && has("Report.sso") && has("ss3.par")
        phase = if (resume || !is.null(start_par)) last_phase
        if (resume) start_par = file.path(dir, "ss3.par")
        phase_files = list.files(dir, "^ss3[.]p[0-9]{2}$", full.names = TRUE)
        stopped = !rerun && is.null(start_par) && !has("Report.sso") && length(phase_files) > 0
        if (stopped) {
            start_par = max(phase_files)
            phase = min(as.integer(sub(".*[.]p", "", start_par)) + 1L, last_phase)
        }
        unlink(setdiff(phase_files, if (stopped) start_par))
        from_control = set
        if (!is.null(start_par)) set$jitter = 0
        if (!is.null(start_par)) start_par = {f = tempfile(); file.copy(start_par, f); f}
        unlink(file.path(dir, c("Report.sso", "covar.sso", "ss3.std", "ss3.cor", "ss3.par")))      # results of an earlier run
        # in a process of its own (not on Windows): writing takes 1 GB, which R would hold for as long as SS3 runs
        written = parallel::mclapply(1:2, function(i) if (i == 1L) try(write_model(dir, set, start_par)), mc.cores = if (.Platform$OS.type == "windows") 1L else 2L)
        if (inherits(written[[1]], "try-error")) stop(written[[1]])
        r4ss::run(dir, exe = exe, extras = paste(c("-cbs 300000000 -gbs 1200000000", if (!hess) "-nohess", if (!is.null(phase)) paste("-phase", phase)), collapse = " "),
                  skipfinished = FALSE, verbose = FALSE)
        if (!has("Report.sso") || (hess && !has("ss3.std"))) stop("SS3 did not finish in ", dir, call. = FALSE)
        if (resume || restore || stopped) write_model(dir, from_control)
        invisible(dir)
    }

