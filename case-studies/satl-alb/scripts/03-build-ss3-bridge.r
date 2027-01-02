# Nicholas Ducharme-Barth
# 2026/12/26
# Bridge the rebuilt SS3 model of South Atlantic albacore to what opal 0.2.9001
# can do, one change at a time; every step is an SS3 run. Not the ICCAT assessment.
#
#   00-rebuild           the rebuilt reference model (02-build-ss3-rebuild.r)
#   01-lengths           lengths corrected (README A1, A13)
#   02-simple-devs       recruitment deviations need not sum to zero
#   03-index-month-1     indices observed at the start of the year
#   04-length-grid       one length grid for data and population (15-165 cm by 5), and opal's way
#                        with small proportions: no tail compression, constant 1e-7, not 0.001
#   05-initial-f         initial F of fleet 2 fixed at the value estimated in 04.
#                        Before 06, because SS3 does not fit an initial catch with
#                        Pope's equation: estimated there, initial F goes to 0
#   06-catch-pulse       the year's catch taken at once at the start of the year,
#                        before natural mortality, with the weights and lengths of
#                        that moment (a first season of 0.01 months, Pope's equation). SS3
#                        then stops at 95% of a fleet's or an age's fish, and leaves out the
#                        rest of the catch; its penalty for that is weighted by 1000 from
#                        here on, because opal always takes the whole catch. With the weight
#                        at 1 there are solutions with half the biomass in 2024 that leave
#                        out catch, at almost the same likelihood
#   07-age-selectivity   selectivity by age instead of by length (same forms, indices mirror
#                        their fleet). opal turns selectivity by length into selectivity by
#                        age, and then predicts the lengths and the mean weight of the catch
#                        as if a fleet took the fish of one age whatever their length. With
#                        selectivity by age SS3 does the same. ln(width) >= -1, no plateau
#
# opal has these properties built in: no sum-to-zero rule, records and catch at the
# start of the time step, one length grid, no likelihood for an initial catch, one
# weight at age for all fleets.
# Finished models are skipped unless SATL_ALB_RERUN=true.
#
# OUTPUTS:
#   case-studies/satl-alb/model-files/ss3/<step>/
#   case-studies/satl-alb/vignettes/data/satl-alb-ss3-bridge-cache.rds
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

#_____________________________________________________________________________
# Packages
    library(data.table)
    library(r4ss)

#_____________________________________________________________________________
# Paths, data and the functions that write, run and read the models
    proj_dir  = this.path::this.proj()
    dir_case  = file.path(proj_dir, "case-studies", "satl-alb")
    source(file.path(dir_case, "scripts", "ss3-model-functions.r"))

#_____________________________________________________________________________
# Steps: each adds its changes to the step before
    changes = list(
        "01-lengths"       = list(lengths = "length-comps-corrected.csv"),
        "02-simple-devs"   = list(recdev_type = 2),
        "03-index-month-1" = list(index_month = 1),
        "04-length-grid"   = list(pop_bin = 5, pop_range = c(15, 160), addtocomp = 1e-7, tail = -1))
    steps = Reduce(modifyList, changes, init = ref_set, accumulate = TRUE)
    names(steps) = c("00-rebuild", names(changes))
    dirs = setNames(file.path(dir_ss3, names(steps)), names(steps))
    out = parallel::mclapply(names(changes), function(j) try(run_model(dirs[[j]], steps[[j]], hess = TRUE)),
                             mc.cores = cores, mc.preschedule = FALSE)
    if (any(vapply(out, inherits, NA, "try-error"))) stop(unlist(out[vapply(out, inherits, NA, "try-error")]))
    r04 = SS_output(dirs[["04-length-grid"]], covar = FALSE, verbose = FALSE, printstats = FALSE)
    init_f = r04$parameters$Value[grepl("^InitF", r04$parameters$Label)]
    stopifnot(length(init_f) == 1L)
    steps[["05-initial-f"]] = modifyList(steps[["04-length-grid"]],
                                         list(init_se = 10, init_f = paste("0 2", init_f, "0 99 0 -1")))
    steps[["06-catch-pulse"]] = modifyList(steps[["05-initial-f"]], list(short_season = 0.01, crash_lambda = 1000))
    steps[["07-age-selectivity"]] = modifyList(steps[["06-catch-pulse"]], list(sel_age = TRUE))
    # 07 is run twice, the second time from the first's estimates, for a gradient near 0
    first = file.path(tempfile("first"), "run")
    dir.create(first, recursive = TRUE)
    if (rerun || !dir.exists(file.path(dir_ss3, "07-age-selectivity"))) {
        run_model(first, steps[["07-age-selectivity"]], hess = FALSE)
        steps[["07-age-selectivity"]]$start_from = file.path(first, "ss3.par")
    }
    last = c("05-initial-f", "06-catch-pulse", "07-age-selectivity")
    dirs[last] = file.path(dir_ss3, last)
    out = parallel::mclapply(last, function(j) try(run_model(dirs[[j]], steps[[j]], hess = TRUE)), mc.cores = cores)
    if (any(vapply(out, inherits, NA, "try-error"))) stop(unlist(out[vapply(out, inherits, NA, "try-error")]))

#_____________________________________________________________________________
# Other minima: step 06 from 24 jittered starts, because it has a second one, and step 07 from 8
# (no Hessian, temporary directories; 4 min)
    file_jitter = file.path(dir_cache, "satl-alb-ss3-bridge-jitter.rds")
    g = rbind(data.table(model = "06-catch-pulse", seed = 1:24), data.table(model = "07-age-selectivity", seed = 1:8))
    if (rerun || !file.exists(file_jitter) || nrow(readRDS(file_jitter)) != nrow(g)) {
        nll_par = function(dir) as.numeric(sub(".*value = ([^ ]+) .*", "\\1", readLines(file.path(dir, "ss3.par"), n = 1)))
        out = parallel::mclapply(seq_len(nrow(g)), function(i) {
            j = g$model[i]
            d = file.path(tempfile("jitter"), "run")
            dir.create(d, recursive = TRUE)
            ok = !inherits(try(run_model(d, modifyList(steps[[j]], list(start_from = NULL, jitter = 0.1, seed = i)), hess = FALSE)), "try-error")
            if (!ok) return(data.table(model = j, seed = g$seed[i], nll = NA_real_))
            r = SS_output(d, covar = FALSE, verbose = FALSE, printstats = FALSE)
            dq = r$derived_quants
            taken = as.data.table(r$catch)[Obs > 0 & Yr >= 1956, Exp / Obs]          # share of the catch taken
            data.table(model = j, seed = g$seed[i], nll = nll_par(d), nll_step = nll_par(dirs[[j]]),
                       gradient = r$maximum_gradient_component, ssb0 = dq["SSB_Virgin", "Value"],
                       ssb2024 = dq["SSB_2024", "Value"], crash_penalty = r$likelihoods_used["Crash_Pen", "values"],
                       least_taken = min(taken))
        }, mc.cores = cores, mc.preschedule = FALSE)
        out = rbindlist(out, fill = TRUE)
        stopifnot(!anyDuplicated(out[is.finite(nll), .(model, gradient)]))        # no run is a copy of another
        saveRDS(out, file_jitter)
    }
    jitter_runs = readRDS(file_jitter)
    print(jitter_runs)

#_____________________________________________________________________________
# Step 07 with SS3's own weight (1) on leaving out catch: how much of its result rests on taking the whole catch
    file_w1 = file.path(dir_cache, "satl-alb-ss3-bridge-weight1.rds")
    if (rerun || !file.exists(file_w1)) {
        d = file.path(tempfile("weight1"), "run")
        dir.create(d, recursive = TRUE)
        run_model(d, modifyList(steps[["07-age-selectivity"]], list(crash_lambda = 1, start_from = file.path(dirs[["07-age-selectivity"]], "ss3.par"))), hess = TRUE)
        r = SS_output(d, covar = TRUE, verbose = FALSE, printstats = FALSE)
        dq = r$derived_quants
        saveRDS(data.table(ssb0 = dq["SSB_Virgin", "Value"], ssb0_se = dq["SSB_Virgin", "StdDev"], ssb2024 = dq["SSB_2024", "Value"],
                           ssb2024_se = dq["SSB_2024", "StdDev"], gradient = r$maximum_gradient_component,
                           least_taken = min(as.data.table(r$catch)[Obs > 0 & Yr >= 1956, Exp / Obs])), file_w1)
    }
    print(readRDS(file_w1))

#_____________________________________________________________________________
# Results
    res = parallel::mclapply(names(steps), function(j) get_res(j, dirs[[j]], TRUE), mc.cores = cores)
    bad = vapply(res, inherits, NA, "try-error")
    if (any(bad)) stop("reading results failed: ", paste(names(steps)[bad], collapse = "; "), "\n", res[bad][[1]])
    cache = lapply(setNames(nm = names(res[[1]])), function(k) rbindlist(lapply(res, `[[`, k), fill = TRUE))
    cache$settings = steps
    cache$session = list(r4ss = as.character(packageVersion("r4ss")), r = R.version.string, ss3 = "3.30.23.1")
    saveRDS(cache, file.path(dir_cache, "satl-alb-ss3-bridge-cache.rds"))
    print(cache$summary, digits = 5)
    print(cache$series[year == 1956, .(model, ssb_1956 = ssb, unfished = cache$summary$ssb0)])
    stopifnot(all(cache$summary$gradient < 1e-3),
              all(jitter_runs[is.finite(nll), nll > nll_step - 0.01], na.rm = TRUE),
              all(cache$series[year == 1956, ssb] < 0.98 * cache$summary$ssb0))   # the stock starts fished
