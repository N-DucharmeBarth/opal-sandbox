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
# Paths, data, settings of the reference case (ref_set), write_model() and run_model()
    source(file.path(this.path::this.proj(), "case-studies", "atl-bet", "scripts", "ss3-model-functions.r"))
    dir_tmp = file.path(Sys.getenv("ATL_BET_TMP", tempdir()), "atl-bet-sens")    # ATL_BET_TMP keeps the sensitivity runs between calls of this script
    dir.create(dir_tmp, recursive = TRUE, showWarnings = FALSE)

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
