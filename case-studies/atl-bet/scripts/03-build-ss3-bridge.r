# Nicholas Ducharme-Barth
# 2026/12/25
# Atlantic bigeye tuna: bridge the rebuilt Stock Synthesis model, one change at a time, to a model that opal can
# represent. Each step is an SS3 run and changes one thing in the step before it. The models are rebuilt from
# public sources; they are NOT the ICCAT assessment.
#
# Steps:
#   01-lengths         corrected lengths (class limits respected, duplicated fish counted once)
#   02-fleet-split     selectivity that changes over time (blocks of fleets 3 and 6, random walk of fleet 8) as
#                      separate fleets with their own constant selectivity
#   03-double-normal   double normals instead of cubic splines, all scaled to their end levels as in opal
#   04-quarters        each quarter is a time step with ages in quarters and its own recruitment
#   05-growth          Richards growth from age 0, without SS3's linear part below age 1
#   06-length-grid     one length grid for population and data, no tail compression, small constant
#   07-index-start     indices and lengths observed at the start of the quarter; without the 10 length samples (of
#                      1,790) from quarters in which their fleet has no catch, which opal cannot predict
#   08-catch-pulse     catch taken at once at the start of the quarter; SS3's penalty on leaving out catch is
#                      weighted by 1000, because opal always takes the whole catch
#   09-age-selectivity selectivity by age, as opal uses it
#
# From step 03 on the models have local solutions. Each is fitted without standard errors from its control file, from
# random starts (SS3's jitter, 0.1) and, with the same parameters, from the solutions of the steps before and after it.
# The best solution is run again for the full report, and in another folder for the standard errors. That run
# calculates them for the parameters, SSB0, the reference points and SSB of 2023 only (standard-errors.csv), because
# SS3 reads a temporary file of up to 7 GB once for each derived quantity. Hours of computing; what is finished is skipped, so the
# script can be stopped and started again (ATL_BET_WORK: a folder for the runs from the different starts).
# ATL_BET_RERUN=true starts anew. ATL_BET_CORES (default 4) models run at the same time.
#
# OUTPUTS:
#   case-studies/atl-bet/model-files/ss3/01-lengths/ ... 09-age-selectivity/
#   case-studies/atl-bet/vignettes/data/atl-bet-ss3-bridge-cache.rds
#   case-studies/atl-bet/vignettes/data/atl-bet-ss3-bridge-starts.rds   all starts
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

    source(file.path(this.path::this.proj(), "case-studies", "atl-bet", "scripts", "ss3-model-functions.r"))

#_____________________________________________________________________________
# Steps
    # bias adjustment of quarterly deviations [A]: the assessment's years, in steps; the maximum is lower,
    # because the data say less about one quarter than about a year
    bias_q = c(step_of(1915, 1), step_of(1978, 1), step_of(2021, 4), step_of(2035, 4), 0.8)
    changes = list(
        "01-lengths"         = list(lengths = "n_corrected"),
        "02-fleet-split"     = list(split = TRUE),
        "03-double-normal"   = list(dn_all = TRUE),
        "04-quarters"        = list(quarters = TRUE, bias = bias_q),
        "05-growth"          = list(growth_from_0 = TRUE),
        "06-length-grid"     = list(pop_bin = 4, pop_range = c(20, 220), tail = -1, addtocomp = 1e-7),
        "07-index-start"     = list(index_start = TRUE, drop_no_catch = TRUE),
        "08-catch-pulse"     = list(short_season = 0.01, crash_lambda = 1000),
        "09-age-selectivity" = list(sel_age = TRUE))
    steps = Reduce(function(set, change) modifyList(set, change), changes, accumulate = TRUE, ref_set)
    names(steps) = c("00-rebuild", names(changes))
    dirs = setNames(file.path(dir_ss3, names(steps)), names(steps))

#_____________________________________________________________________________
# Run
    each = function(x, f) {                                            # in parallel; stops on errors
        out = parallel::mclapply(x, function(i) try(f(i)), mc.cores = cores, mc.preschedule = FALSE)
        bad = vapply(out, inherits, NA, "try-error")
        if (any(bad)) stop(paste(out[bad], collapse = "\n"))
        out
    }
    nll_of = function(dir) as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", readLines(file.path(dir, "ss3.par"), n = 1L)))
    each(names(steps)[2:3], function(j) run_model(dirs[[j]], steps[[j]], hess = TRUE))

    work = Sys.getenv("ATL_BET_WORK", file.path(tempdir(), "starts"))
    file_starts = file.path(dir_cache, "atl-bet-ss3-bridge-starts.rds")
    multi = names(steps)[4:10]                                         # steps with several starts
    if (rerun || !file.exists(file_starts)) {
        fit = function(x) {
            if (grepl("jitter", x$start)) Sys.sleep(2 * as.integer(sub("jitter ", "", x$start)))    # seeded by the clock, in seconds
            set = steps[[x$step]]
            if (grepl("jitter", x$start)) set$jitter = 0.1
            tryCatch(run_model(x$dir, set, hess = FALSE, start_par = if (!is.na(x$par)) x$par), error = function(e) message(conditionMessage(e)))
            if (!file.exists(file.path(x$dir, "Report.sso"))) return(data.table(step = x$step, start = x$start, dir = x$dir, nll = NA_real_))
            r = SS_output(x$dir, covar = FALSE, verbose = FALSE, printstats = FALSE)
            v = function(l) r$derived_quants$Value[match(l, r$derived_quants$Label)]
            data.table(step = x$step, start = x$start, dir = x$dir, nll = nll_of(x$dir), gradient = r$maximum_gradient_component,
                       ssb0 = v("SSB_Virgin"), ssb2023 = v(if (set$quarters) paste0("SSB_", step_of(2023, 1)) else "SSB_2023"),
                       crash = r$likelihoods_used["Crash_Pen", "values"], least_taken = as.data.table(r$catch)[Obs > 0, min(Exp / Obs)])
        }
        job = function(step, start, par = NA) list(step = step, start = start, par = par, dir = file.path(work, step, gsub(" ", "-", start)))
        first = unlist(lapply(multi, function(j) lapply(c("control file", paste("jitter", seq_len(if (j == multi[7]) 5 else 2))),
                                                        function(k) job(j, k))), recursive = FALSE)
        starts = rbindlist(each(first, fit), fill = TRUE)
        best = function(j) starts[step == j][which.min(nll)]
        same = multi[2:6]                                              # steps 04-08 have the same parameters
        second = unlist(lapply(seq_along(same), function(i) lapply(setdiff(c(i - 1L, i + 1L), c(0L, length(same) + 1L)), function(k)
            job(same[i], paste("solution of", same[k]), file.path(best(same[k])$dir, "ss3.par")))), recursive = FALSE)
        starts = rbind(starts, rbindlist(each(second, fit), fill = TRUE), fill = TRUE)
        print(starts[order(step, nll), !"dir"])
        each(multi, function(j) {
            d = dirs[[j]]; par = file.path(best(j)$dir, "ss3.par")
            at_best = function(dir) file.exists(file.path(dir, "ss3.par")) && abs(nll_of(dir) - best(j)$nll) < 0.01
            if (!at_best(d)) unlink(file.path(d, "standard-errors.csv"))
            if (!at_best(d) || !file.exists(file.path(d, "ss_summary.sso"))) {              # SS3 writes this file last
                unlink(file.path(d, c("Report.sso", "ss_summary.sso")))
                run_model(d, steps[[j]], hess = FALSE, start_par = par, restore = TRUE)
            }
            f = file.path(d, "standard-errors.csv")
            if (!file.exists(f)) {
                se = file.path(work, j, "standard-errors")
                year = if (steps[[j]]$quarters) step_of(2023L, 1L) else 2023L
                if (!at_best(se)) unlink(file.path(se, "ss3.std"))
                run_model(se, modifyList(steps[[j]], list(sd_year = year)), hess = TRUE, start_par = par)
                r = SS_output(se, covar = TRUE, verbose = FALSE, printstats = FALSE)
                if (!at_best(se)) stop(j, ": the run with standard errors is at another solution")
                x = rbind(as.data.table(r$derived_quants)[, .(label = Label, value = Value, se = as.numeric(StdDev))],
                          as.data.table(r$parameters)[, .(label = Label, value = Value, se = as.numeric(Parm_StDev))])
                fwrite(x[se > 0], f)
            }
            if (!at_best(d)) stop(j, ": the final run is at another solution")
        })
        saveRDS(starts[, !"dir"], file_starts)
    }

#_____________________________________________________________________________
# Results by year. In the quarterly steps SSB is that of the first quarter, recruitment the sum of four
# quarters, F/FMSY the mean of four quarters, and MSY four times the quarterly one
    get_res = function(j) {
        f_se = file.path(dirs[[j]], "standard-errors.csv")                    # steps 03 to 09
        r = SS_output(dirs[[j]], covar = !file.exists(f_se), verbose = FALSE, printstats = FALSE)
        Q = steps[[j]]$quarters
        dq = as.data.table(r$derived_quants)[, .(Label, Value, StdDev = as.numeric(StdDev))]
        p = as.data.table(r$parameters)
        if (file.exists(f_se)) {
            se = fread(f_se)
            stopifnot(abs(se[label == "SSB_Virgin", value] / dq[Label == "SSB_Virgin", Value] - 1) < 1e-4)
            dq[, StdDev := se[match(dq$Label, label), se]]
            p[, Parm_StDev := se[match(p$Label, label), se]]
        }
        v = function(l) dq[match(l, Label), Value]
        s = function(l) dq[match(l, Label), StdDev]
        lk = r$likelihoods_used
        years = 1950:2023
        first = if (Q) step_of(years, 1L) else years                         # label of the first quarter
        mean4 = function(l) rowMeans(sapply(0:3, function(q) v(paste0(l, first + q))))
        nll = as.numeric(sub(".*function value = ([0-9.]+).*", "\\1", readLines(file.path(dirs[[j]], "ss3.par"), n = 1L)))
        f = if (Q) mean4("F_") else v(paste0("F_", years))
        list(summary = data.table(model = j, nll = nll, survey = lk["Survey", "values"], length = lk["Length_comp", "values"],
                                  recruitment = lk["Recruitment", "values"], priors = lk["Parm_priors", "values"],
                                  crash = lk["Crash_Pen", "values"], gradient = r$maximum_gradient_component,
                                  n_par = r$N_estimated_parameters, ssb0 = v("SSB_Virgin"), ssb0_se = s("SSB_Virgin"),
                                  ssb2023 = v(paste0("SSB_", first[74])), ssb2023_se = s(paste0("SSB_", first[74])),
                                  ssb_msy = v("SSB_MSY"), f_fmsy = f[74], msy = v("Dead_Catch_MSY") * if (Q) 4 else 1),
             series = data.table(model = j, year = years, ssb = v(paste0("SSB_", first)), ssb_se = s(paste0("SSB_", first)),
                                 ssb_msy = v("SSB_MSY"), f_fmsy = f,
                                 recruits = if (Q) 4 * mean4("Recr_") else v(paste0("Recr_", years))),
             cpue = as.data.table(r$cpue)[, .(model = j, index = ifelse(Fleet == 11, "longline", "buoy"), time = Yr, obs = Obs, exp = Exp, se = SE_input)],
             lendbase = as.data.table(r$lendbase)[, .(obs = sum(Obs * Nsamp_adj) / sum(Nsamp_adj), exp = sum(Exp * Nsamp_adj) / sum(Nsamp_adj)),
                                                  by = .(fleet = Fleet, bin = Bin)][, model := j],
             par = p[Phase > 0 & !grepl("RecrDev", Label), .(model = j, label = Label, value = Value, se = as.numeric(Parm_StDev), min = Min, max = Max)])
    }
    res = parallel::mclapply(names(steps), get_res, mc.cores = cores)
    bad = vapply(res, inherits, NA, "try-error")
    if (any(bad)) stop("reading results failed: ", paste(names(steps)[bad], collapse = "; "), "\n", res[bad][[1]])
    cache = lapply(setNames(nm = names(res[[1]])), function(k) rbindlist(lapply(res, `[[`, k), fill = TRUE))
    cache$settings = steps
    cache$starts = readRDS(file_starts)
    cache$session = list(r4ss = as.character(packageVersion("r4ss")), r = R.version.string, ss3 = "3.30.23.1")
    saveRDS(cache, file.path(dir_cache, "atl-bet-ss3-bridge-cache.rds"))
    print(cache$summary, digits = 5)
    stopifnot(all(cache$summary$gradient < 1e-3))
