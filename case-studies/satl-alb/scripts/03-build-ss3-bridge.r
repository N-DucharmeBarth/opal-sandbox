# Nicholas Ducharme-Barth
# 2026/12/26
# Bridge the rebuilt SS3 model of South Atlantic albacore to what opal 0.2.9001
# can do, one change at a time; every step is an SS3 run. Not the ICCAT assessment.
#
#   00-rebuild           the rebuilt reference model (02-build-ss3-rebuild.r)
#   01-lengths           lengths corrected (README A1, A13)
#   02-simple-devs       recruitment deviations need not sum to zero
#   03-index-month-1     indices observed at the start of the year
#   04-length-grid       one length grid for data and population (15-165 cm by 5),
#                        constant added to the compositions 1e-7, not 0.001
#   05-initial-f         initial F of fleet 2 fixed at the value estimated in 04.
#                        Before 06, because SS3 does not fit an initial catch with
#                        Pope's equation: estimated there, initial F goes to 0
#   06-catch-pulse       the year's catch taken at once at the start of the year,
#                        before natural mortality, with the weights and lengths of
#                        that moment (a first season of 0.01 months, Pope's equation)
#
# opal has these properties built in: no sum-to-zero rule, records and catch at the
# start of the time step, one length grid, no likelihood for an initial catch.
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
        "04-length-grid"   = list(pop_bin = 5, pop_range = c(15, 160), addtocomp = 1e-7))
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
    steps[["06-catch-pulse"]] = modifyList(steps[["05-initial-f"]], list(short_season = 0.01))
    last = c("05-initial-f", "06-catch-pulse")
    dirs[last] = file.path(dir_ss3, last)
    out = parallel::mclapply(last, function(j) try(run_model(dirs[[j]], steps[[j]], hess = TRUE)), mc.cores = cores)
    if (any(vapply(out, inherits, NA, "try-error"))) stop(unlist(out[vapply(out, inherits, NA, "try-error")]))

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
              all(cache$series[year == 1956, ssb] < 0.98 * cache$summary$ssb0))   # the stock starts fished
