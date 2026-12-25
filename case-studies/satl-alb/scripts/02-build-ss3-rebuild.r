# Nicholas Ducharme-Barth
# 2026/12/25
# Rebuild the Stock Synthesis reference model of the 2026 ICCAT South Atlantic
# albacore assessment from the reports and ICCAT's public files, and compare it
# with the printed results. The authors' SS3 files are not public: this is a
# rebuild, NOT the ICCAT assessment.
#
# Settings are marked in the code: [P] printed in SCRS/2026/156 or the meeting
# reports, [F] read from a printed figure, [T] tuned to printed results,
# [A] assumption. README.md gives the pages, reasons and effects.
#
# Models (all with the lengths AS PUBLISHED, length-comps.csv):
#   00-rebuild            reference model S05 (all indices)
#   00-rebuild-no-brury   S05 without the Brazil-Uruguay longline index
#   00-rebuild-no-ctp2    S05 without the Chinese Taipei index of 1981-2024
# and one-at-a-time sensitivities to the settings that are not printed, which
# are run in a temporary directory; only their results are kept.
#
# Finished models are skipped unless SATL_ALB_RERUN=true.
# SATL_ALB_CORES (default 4) models run at the same time.
#
# OUTPUTS:
#   case-studies/satl-alb/model-files/ss3/<model>/
#   case-studies/satl-alb/vignettes/data/satl-alb-ss3-rebuild-cache.rds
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
# Models and sensitivities
    with_set = function(...) utils::modifyList(ref_set, list(...))
    models = list(
        "00-rebuild"          = ref_set,
        "00-rebuild-no-brury" = with_set(drop = "BRA_URY_LL"),
        "00-rebuild-no-ctp2"  = with_set(drop = "CTP_LL_TB2"))
    sens = list(
        "weight exponent 3.0793"              = with_set(wtlen_b = 3.0793),
        "population bins 5 cm"                = with_set(pop_bin = 5),
        "spawning in month 12"                = with_set(spawn = 12),
        "main deviations to 2022"             = with_set(main_end = 2022),
        "no bias adjustment"                  = with_set(bias = c(1955, 1975, 2018, 2023, 0)),
        "bias adjustment to 0.8"              = with_set(bias = c(1955, 1975, 2018, 2023, 0.8)),
        "initial F fixed at 0.065"            = with_set(init_se = 10, init_f = "0 2 0.065 0 99 0 -1"),
        "tail compression off, constant 1e-4" = with_set(tail = -1, addtocomp = 1e-4),
        "1,050 t for fleet 3 in 1956"         = with_set(catch_1956_f3 = 1050),
        "all 211 length samples"              = with_set(all_samples = TRUE),
        "corrected lengths"                   = with_set(lengths = "length-comps-corrected.csv"))
    # start values moved at random by up to 10% of their bounds range, as in SCRS/2026/156
    n_jitter = 12L
    sens = c(sens, setNames(lapply(seq_len(n_jitter), function(i) with_set(jitter = 0.1, seed = i)),
                            sprintf("jitter %02d", seq_len(n_jitter))))
    dirs = c(setNames(file.path(dir_ss3, names(models)), names(models)),
             setNames(file.path(dir_tmp, gsub("[^a-z0-9]+", "-", tolower(names(sens)))), names(sens)))
    sets = c(models, sens)
    jobs = names(sets)
    out = parallel::mclapply(jobs, function(j) try(run_model(dirs[[j]], sets[[j]], hess = j %in% names(models))),
                             mc.cores = cores, mc.preschedule = FALSE)
    if (any(vapply(out, inherits, NA, "try-error"))) stop(unlist(out[vapply(out, inherits, NA, "try-error")]))

#_____________________________________________________________________________
# Results
    res = parallel::mclapply(jobs, function(j) get_res(j, dirs[[j]], j %in% names(models)), mc.cores = cores)
    bad = vapply(res, inherits, NA, "try-error")
    if (any(bad)) stop("reading results failed: ", paste(jobs[bad], collapse = "; "), "\n", res[bad][[1]])
    cache = lapply(setNames(nm = names(res[[1]])), function(k) rbindlist(lapply(res, `[[`, k), fill = TRUE))
    # ramp that r4ss would recommend for the reference model, to judge the tuned maximum
    ramp = SS_fitbiasramp(SS_output(dirs[["00-rebuild"]], verbose = FALSE, printstats = FALSE),
                          plot = FALSE, print = FALSE, verbose = FALSE)
    cache$bias_ramp_r4ss = ramp$df
    cache$settings = sets
    cache$session = list(r4ss = as.character(packageVersion("r4ss")), r = R.version.string, ss3 = "3.30.23.1")
    saveRDS(cache, file.path(dir_cache, "satl-alb-ss3-rebuild-cache.rds"))
    print(cache$summary, digits = 5)
    print(cache$bias_ramp_r4ss)
    stopifnot(all(cache$summary[!grepl("^jitter", model), gradient] < 1e-3))
