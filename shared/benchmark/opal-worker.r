# Nicholas Ducharme-Barth
# 2026/12/26
# One opal measurement of the benchmark, in an R process of its own. Called by benchmark-ss3-opal.r:
#   Rscript --no-init-file opal-worker.r <mode> <stock> <work folder> <output file> [<b0 factor> | <evaluations> | <SS3 folder>]
# Modes:
#   prepare   writes opal's configuration O1 (and SS3's parameter values in it) to <work folder>/cfg.rds
#   fit       set-up and fit from the common start; argument: the factor on B0
#   se        standard errors at the solution of the first fit
#   eval      objective and gradient at different parameter values; argument: how many
#   compare   opal at the parameter values of an SS3 run; argument: the folder of the run
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

    t_start = proc.time()[["elapsed"]]            # seconds since R started
    clock = function() proc.time()[["elapsed"]]
    peak_mb = function() {                        # largest resident memory of this process so far
        x = grep("^VmHWM", readLines("/proc/self/status"), value = TRUE)
        as.numeric(gsub("[^0-9]", "", x)) / 1024
    }
    arg = commandArgs(trailingOnly = TRUE)
    mode = arg[1]; stock = arg[2]; dir_work = arg[3]; file_out = arg[4]
    mem = c(r = peak_mb())
    .libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-0.2.9001"), .libPaths()))
    time = c(start_r = t_start)
    t0 = clock()
    suppressMessages(library(opal))
    options(opal.quiet = TRUE)
    time[["packages"]] = clock() - t0
    mem[["packages"]] = peak_mb()

#_____________________________________________________________________________
# The case study's own code: the expressions of its script 04 before the first evaluation
    case_study = function() {
        env = new.env(parent = globalenv())
        env$source = function(file) sys.source(file, env)
        f = file.path(this.path::this.proj(), "case-studies", stock, "scripts", paste0("04-convert-fit-", stock, "-opal.r"))
        code = parse(f)
        first = vapply(code, function(x) if (is.call(x) && identical(x[[1]], as.name("="))) deparse(x[[2]])[1] else "", "")
        stop_at = match("o0", first)
        stopifnot(!is.na(stop_at), 'cfgs[["O1"]]' %in% first[seq_len(stop_at)], "get_report" %in% first[seq_len(stop_at)])
        for (i in seq_len(stop_at - 1L)) eval(code[[i]], env)
        env
    }
    # configuration to objective, as in script 04; stages timed
    set_up = function(cfg) {
        t = clock()
        s = opal_setup(cfg);   t = c(t, clock())
        o = opal_obj(s);       t = c(t, clock())
        b = opal_build(o);     t = c(t, clock())
        list(build = b, time = setNames(diff(t), c("opal_setup", "opal_obj", "opal_build")))
    }

#_____________________________________________________________________________
    if (mode == "prepare") {
        env = case_study()
        saveRDS(env$cfgs[["O1"]], file.path(dir_work, "cfg.rds"))
        out = list(ss3_from = env$ss3$age$inputs$dir)
    }

    if (mode == "compare") {
        env = case_study()
        r = r4ss::SS_output(arg[5], covar = FALSE, verbose = FALSE, printstats = FALSE)
        x = env$get_report(env$get_cfg(r))
        out = list(nll = x$nll, penalty = sum(x$report$lp_penalty_w), ssb = x$report$spawning_biomass_y)
    }

    if (mode == "fit") {
        cfg = readRDS(file.path(dir_work, "cfg.rds"))
        s = set_up(cfg)
        mem[["set_up"]] = peak_mb()
        # common start: SS3's estimates, recruitment deviations 0, B0 times the factor
        p = opal_rtmb(s$build)$par
        p[names(p) == "log_B0"] = p[names(p) == "log_B0"] + log(as.numeric(arg[5]))
        p[grepl("^rdev", names(p))] = 0
        # note time, objective and gradient of every evaluation of the optimiser (nlminb); the numbers are not changed
        evals = list()
        note_evals = function(objective, gradient, lower, upper) {
            force(objective); force(gradient)
            list(fn = function(...) {
                     v = objective(...)
                     evals[[length(evals) + 1L]] <<- c(time = clock(), nll = as.numeric(v), gradient = NA)
                     v
                 },
                 gr = function(par, ...) {
                     g = gradient(par, ...)
                     held = (par <= lower + 1e-8 & g > 0) | (par >= upper - 1e-8 & g < 0)     # at a bound
                     evals[[length(evals) + 1L]] <<- c(time = clock(), nll = NA, gradient = max(abs(g[!held])))
                     g
                 })
        }
        suppressMessages(trace("nlminb", where = asNamespace("stats"), print = FALSE, tracer = quote({
            .noted = get("note_evals", globalenv())(objective, gradient, lower, upper)
            objective = .noted$fn; gradient = .noted$gr
        })))
        # settings of script 04
        t0 = clock()
        fit = suppressWarnings(opal_fit(s$build, start = p, newton_steps = 3, control = list(eval.max = 5000, iter.max = 5000)))
        t_fit = clock() - t0
        mem[["fit"]] = peak_mb()
        o = fit$fit$diagnostics$optimisation
        time = c(time, s$time, tape_in_opal_fit = o$elapsed$build, pass = o$elapsed$passes, newton = o$newton$elapsed,
                 checks = t_fit - o$elapsed$total)
        evals = as.data.frame(do.call(rbind, evals))
        t_first = t0 + o$elapsed$build                                # the optimiser starts
        evals$time = evals$time - t_first
        obj = opal_rtmb(fit)
        rp = obj$report(fit$fit$opt$par)
        out = list(evals = evals, passes = lapply(o$passes, `[`, c("objective", "convergence", "message", "iterations", "evaluations")),
                   newton = o$newton[c("steps", "stopped", "elapsed")], n_par = length(p), nll = fit$fit$opt$objective,
                   gradient = o$max_gradient_kkt, penalty = sum(rp$lp_penalty_w), b0 = rp$B0, ssb = rp$spawning_biomass_y)
        f = file.path(dir_work, "opal-fit.rds")
        if (!file.exists(f)) saveRDS(fit, f)
    }

    if (mode == "se") {
        fit = readRDS(file.path(dir_work, "opal-fit.rds"))
        t0 = clock()
        obj = opal_rtmb(fit)
        time[["rebuild"]] = clock() - t0
        mem[["set_up"]] = peak_mb()
        # as in script 04: parameters on a bound, or without curvature, are held
        t0 = clock()
        p = obj$env$last.par.best
        on_bound = unname(p < fit$bounds$lower + 1e-4 | p > fit$bounds$upper - 1e-4)
        h = obj$he(p)
        time[["hessian"]] = clock() - t0
        held = on_bound
        repeat {
            e = eigen(h[!held, !held], symmetric = TRUE)
            if (min(e$values) > 1e-3) break
            held[which(!held)[which.max(abs(e$vectors[, sum(!held)]))]] = TRUE
        }
        t1 = clock()
        sdr = summary(RTMB::sdreport(obj, par.fixed = p, hessian.fixed = h + diag(1e12 * held)))
        time[["sdreport"]] = clock() - t1
        time[["standard_errors"]] = clock() - t0
        mem[["standard_errors"]] = peak_mb()
        i = rownames(sdr) == "spawning_biomass_y"
        out = list(n_par = length(p), n_held = sum(held), n_se = nrow(sdr), ssb = unname(sdr[i, 1]), ssb_se = unname(sdr[i, 2]))
    }

    if (mode == "eval") {
        s = set_up(readRDS(file.path(dir_work, "cfg.rds")))
        obj = opal_rtmb(s$build)
        set.seed(1)
        i = grepl("^rdev", names(obj$par))
        # each at new values, because RTMB keeps the last point
        out = list(seconds = vapply(seq_len(as.integer(arg[5])), function(k) {
            p = obj$par
            p[i] = p[i] + rnorm(sum(i), 0, 0.01)
            t0 = Sys.time()
            v = obj$fn(p); g = obj$gr(p)
            t1 = Sys.time()
            stopifnot(is.finite(v), all(is.finite(g)))
            as.numeric(t1 - t0, units = "secs")
        }, 0))
    }

    out$time = time
    out$memory = mem
    si = sessionInfo()
    out$session = list(r = R.version.string, os = si$running, blas = unname(si$BLAS), opal = as.character(packageVersion("opal")),
                       rtmb = as.character(packageVersion("RTMB")), tmb = as.character(packageVersion("TMB")))
    saveRDS(out, file_out)
