# Nicholas Ducharme-Barth
# 2026/12/26
# Speed and memory of Stock Synthesis (SS3) and opal for the same stock model: the last step of the SS3 bridge and
# opal's model O1 of a case study (same data, estimated parameters and likelihood). One process at a time, one
# thread each; run it on an otherwise idle machine. README.md explains the measurements.
#
#   Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r satl-alb
#   Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r atl-bet
#
# Environment variables (all optional):
#   BENCHMARK_REPS      runs of each fit and standard error calculation (3)
#   BENCHMARK_EVALS     opal evaluations, in each of BENCHMARK_REPS processes (100)
#   BENCHMARK_FACTOR    B0 (unfished recruitment) of the common start relative to SS3's estimate (albacore 1.4,
#                       bigeye 1.2: opal's objective is not finite at 1, and at 1.4 SS3 stops at a gradient of 7e-4)
#   BENCHMARK_SE_YEARS  years (bigeye: quarters) at the end of the series for which SS3 calculates standard errors, or "all".
#                       SS3 needs about the same time for each derived quantity: with fewer years than all the time for
#                       all is an estimate from the time per quantity (albacore: "all"; bigeye: 2, because SS3 reads a
#                       temporary file of 7 GB once for each of 1,483 quantities)
#   BENCHMARK_DIR       work folder. Finished runs in it are not repeated, so use a new one for other settings or another
#                       stock (default: a new temporary folder). Its results are kept
#   BENCHMARK_OUT       output file (case-studies/<stock>/vignettes/data/<stock>-benchmark.rds)
#   BENCHMARK_SS3_DIR   folder with the SS3 model's folder (case-studies/<stock>/model-files/ss3)
#   OPAL_LIB            library with opal 0.2.9001 (/opt/opal-0.2.9001)
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

    suppressMessages(library(data.table))
    env = function(name, default) {x = Sys.getenv(name); if (nzchar(x)) x else default}
    proj_dir = this.path::this.proj()
    stock = c(commandArgs(trailingOnly = TRUE), "")[1]
    # last_phase: SS3's last estimation phase; q_free: catchabilities that SS3 estimates (ln q of the others is solved)
    models = list("satl-alb" = list(ss3 = "07-age-selectivity", last_phase = 5, factor = 1.4, q_free = integer(), se_years = "all"),
                  "atl-bet"  = list(ss3 = "09-age-selectivity", last_phase = 5, factor = 1.2, q_free = 1L, se_years = "2"))
    if (!stock %in% names(models)) stop("Give the stock: ", paste(names(models), collapse = " or "))
    model = models[[stock]]
    reps = as.integer(env("BENCHMARK_REPS", 3))
    n_evals = as.integer(env("BENCHMARK_EVALS", 100))
    se_years = env("BENCHMARK_SE_YEARS", model$se_years)
    b0_factor = as.numeric(env("BENCHMARK_FACTOR", model$factor))
    dir_ss3 = env("BENCHMARK_SS3_DIR", file.path(proj_dir, "case-studies", stock, "model-files", "ss3"))
    file_out = env("BENCHMARK_OUT", file.path(proj_dir, "case-studies", stock, "vignettes", "data", paste0(stock, "-benchmark.rds")))
    dir_work = env("BENCHMARK_DIR", tempfile("benchmark-", dirname(tempdir())))
    dir.create(file.path(dir_work, "results"), recursive = TRUE, showWarnings = FALSE)
    dir_work = normalizePath(dir_work)
    stopifnot(file.exists(file.path(dir_ss3, model$ss3, "ss3.par")), dir.exists(dirname(file_out)))
    message("Work folder: ", dir_work)
    # one thread each, also for the processes started here; script 04 of the bigeye reads its SS3 folder from ATL_BET_SS3_DIR
    Sys.setenv(OMP_NUM_THREADS = 1, OPENBLAS_NUM_THREADS = 1, MKL_NUM_THREADS = 1, ATL_BET_SS3_DIR = dir_ss3)
    exe = file.path(dir_work, "ss3_linux")
    invisible(file.copy(file.path(proj_dir, "executables", "stock-synthesis", "3.30.23.1", "ss3_linux"), exe, overwrite = TRUE))
    Sys.chmod(exe, "0755")

#_____________________________________________________________________________
# Run one process and watch it: time of each piece of its output, largest resident memory (VmHWM) and size of
# SS3's temporary files. Every 50 ms
    now = function() as.numeric(Sys.time())
    cpu_busy = function() {x = as.numeric(strsplit(readLines("/proc/stat", 1), " +")[[1]][2:9]); (sum(x) - sum(x[4:5])) / 100}   # core-seconds
    free_gb = function() as.numeric(gsub("[^0-9]", "", grep("^MemAvailable", readLines("/proc/meminfo"), value = TRUE))) / 1024^2
    run_process = function(command, args, wd) {
        if (free_gb() < 4) stop("Less than 4 GB of memory available")
        busy = cpu_busy()
        t0 = now()
        p = processx::process$new(command, args, wd = wd, stdout = "|", stderr = "2>&1")
        status = file.path("/proc", p$get_pid(), "status")
        out = list(); watch = list(); last = 0
        repeat {
            p$poll_io(50)
            x = p$read_output()
            t = now() - t0
            if (length(x) && any(nzchar(x))) out[[length(out) + 1L]] = list(time = t, text = paste(x, collapse = ""))
            if (t - last > 0.045) {
                last = t
                s = tryCatch(grep("^VmHWM", readLines(status), value = TRUE), error = function(e) character(), warning = function(w) character())
                f = list.files(wd, "[.]tmp$", full.names = TRUE)
                if (length(s)) watch[[length(watch) + 1L]] = c(time = t, memory = as.numeric(gsub("[^0-9]", "", s)) / 1024, disk = sum(file.size(f), na.rm = TRUE) / 1024^2)
            }
            if (!p$is_alive() && !p$is_incomplete_output()) break
        }
        total = now() - t0
        out = rbindlist(out)
        list(status = p$get_exit_status(), total = total, out = out, watch = as.data.table(do.call(rbind, watch)),
             cores_busy = (cpu_busy() - busy) / total)
    }
    # each result is stored when it is finished
    stored = function(name, code) {
        f = file.path(dir_work, "results", paste0(name, ".rds"))
        if (!file.exists(f)) {
            message(format(Sys.time(), "%H:%M:%S "), name)
            x = code
            saveRDS(x, f)
        }
        readRDS(f)
    }

#_____________________________________________________________________________
# opal
    opal_run = function(name, mode, extra = character()) stored(name, {
        f = tempfile(fileext = ".rds")
        r = run_process(file.path(R.home("bin"), "Rscript"), c("--no-init-file", file.path(proj_dir, "shared", "benchmark", "opal-worker.r"),
                                                               mode, stock, dir_work, f, extra), dir_work)
        if (r$status != 0 || !file.exists(f)) stop(name, " failed:\n", paste(r$out$text, collapse = ""))
        c(readRDS(f), list(total = r$total, cores_busy = r$cores_busy))
    })

#_____________________________________________________________________________
# SS3
    # the model's input in a new folder, starting from a par file; change: function of the par file's lines
    ss3_folder = function(name, par, change = identity, years = "all") {
        d = tempfile(paste0(name, "-"), dir_work)
        dir.create(d)
        from = file.path(dir_ss3, model$ss3)
        stopifnot(file.copy(file.path(from, c("data.ss", "control.ss", "forecast.ss", "starter.ss")), d))
        s = readLines(file.path(d, "starter.ss"))
        s[grep("#_init values from par file", s)] = "1 #_init values from par file"
        s[grep("#_jitter", s)] = "0 #_jitter"
        if (years != "all") {
            last = as.integer(sub(" .*", "", grep("#_maxyr_sdreport", s, value = TRUE)))
            s[grep("#_minyr_sdreport", s)] = paste(last - as.integer(years) + 1L, "#_minyr_sdreport")
        }
        writeLines(s, file.path(d, "starter.ss"))
        writeLines(change(readLines(par)), file.path(d, "ss3.par"))
        d
    }
    common_start = function(p) {
        add = function(p, label, x) {
            i = match(label, p) + 1L
            stopifnot(!is.na(i))
            p[i] = format(as.numeric(p[i]) + x, digits = 15)
            p
        }
        i = which(p %in% c("# recdev_early:", "# recdev1:", "# recdev2:", "# Fcast_recruitments:")) + 1L
        p[i] = vapply(strsplit(trimws(p[i]), " +"), function(x) paste(rep("0", length(x)), collapse = " "), "")
        p = add(p, "# SR_parm[1]:", log(b0_factor))
        # opal's index prediction is relative to its mean, so its q does not depend on B0; SS3's does
        for (k in model$q_free) p = add(p, sprintf("# Q_parm[%d]:", k), -log(b0_factor))
        p
    }
    ss3_run = function(name, par, change = identity, hessian = FALSE) stored(name, {
        d = ss3_folder(name, par, change, if (hessian) se_years else "all")
        r = run_process(exe, c(if (!hessian) "-nohess", "-phase", model$last_phase), d)
        writeLines(paste(r$out$text, collapse = ""), file.path(d, "console.txt"))
        if (r$status != 0 || !file.exists(file.path(d, "Report.sso")) || (hessian && !file.exists(file.path(d, "ss3.std"))))
            stop(name, " failed; see ", d)
        text = paste(r$out$text, collapse = "")
        ends = cumsum(nchar(r$out$text))
        time_at = function(pattern, end = FALSE) {                      # when a text was printed
            m = gregexpr(pattern, text)[[1]]
            if (m[1] < 0) return(NA_real_)
            r$out$time[findInterval(as.integer(m) - 1L + if (end) attr(m, "match.length") - 1L else 0L, ends) + 1L]
        }
        # one line per evaluation (objective and gradient); those before the optimiser is finished
        ev = data.table(time = time_at("-log\\(L\\): "),
                        nll = as.numeric(regmatches(text, gregexpr("(?<=-log\\(L\\): )[^ ]+", text, perl = TRUE))[[1]]))
        finished = time_at("Optimization completed")[1]
        stopifnot(is.finite(finished))
        ev = ev[time <= finished]
        ev = ev[seq_len(.N - (nrow(ev) > 1L && ev$time[.N] == finished))]    # the evaluation after the last iteration
        head = as.numeric(regmatches(readLines(file.path(d, "ss3.par"), 1), gregexpr("[-0-9.]+(e[-+]?[0-9]+)?", readLines(file.path(d, "ss3.par"), 1)))[[1]])
        s = strsplit(readLines(file.path(d, "ss_summary.sso")), " ")
        val = setNames(as.numeric(vapply(s, `[`, "", 2L)), vapply(s, `[`, "", 1L)) |> suppressWarnings()
        se = setNames(as.numeric(vapply(s, `[`, "", 3L)), names(val)) |> suppressWarnings()
        y = grep("^SSB_[0-9]+$", names(val), value = TRUE)
        se_time = c(time_at("Calculating Hessian")[1], time_at("Differentiating")[1], time_at("Starting standard error calculations[. ]+done", TRUE)[1])
        se = replace(se, se == 0, NA)
        # derived quantities: SS3 lists its groups of them when it has recorded the calculations. Then it goes through the
        # record once for each quantity
        derived = list()
        if (hessian) {
            n = length(readLines(file.path(d, "ss3.std"))) - 1L - head[1]
            listed = time_at("\\n1, 2,[ 0-9,]+")[1]
            done = time_at("\\n1, 2,[ 0-9,]+ done", TRUE)[1]
            stopifnot(is.finite(done - listed), n > 0)
            derived = list(n = n, per_quantity = (done - listed) / n)
        }
        list(folder = d, total = r$total, derived = derived, set_up = ev$time[1], finished = finished, evals = ev[, .(time = time - ev$time[1], nll)],
             n_par = head[1], nll = head[2], gradient = head[3], b0 = val[["SSB_Virgin"]], ssb = val[y], ssb_se = se[y], ssb_label = y,
             se_time = se_time,
             n_yearly = sum(grepl("^(SSB|Recr|SPRratio|F|Bratio)_[0-9]+$", names(val))),        # derived quantities by year
             memory_fit = r$watch[time <= finished, max(memory)], memory = max(r$watch$memory),
             disk = max(r$watch$disk), cores_busy = r$cores_busy, version = sub(";.*", "", sub("^#", "", s[[1]][1])))
    })

#_____________________________________________________________________________
# The runs. SS3 and opal in turn, so that a change in the machine's speed affects both
    prep = opal_run("prepare", "prepare")
    par_mle = file.path(dir_ss3, model$ss3, "ss3.par")
    res = list(fit = list(), se = list(), nose = list(), eval = list())
    for (i in seq_len(reps)) {
        res$fit[[i]] = list(SS3 = ss3_run(paste0("ss3-fit-", i), par_mle, common_start),
                            opal = opal_run(paste0("opal-fit-", i), "fit", b0_factor))
        # standard errors at the solution of the first fit; SS3 with and without them
        solution = file.path(res$fit[[1]]$SS3$folder, "ss3.par")
        res$nose[[i]] = ss3_run(paste0("ss3-solution-", i), solution)
        res$se[[i]] = list(SS3 = ss3_run(paste0("ss3-se-", i), solution, hessian = TRUE), opal = opal_run(paste0("opal-se-", i), "se"))
        res$eval[[i]] = opal_run(paste0("opal-eval-", i), "eval", n_evals)
    }
    compare = opal_run("compare", "compare", res$fit[[1]]$SS3$folder)

#_____________________________________________________________________________
# Tables. Times of SS3's standard errors: see BENCHMARK_SE_YEARS
    tolerance = 1e-4                                                    # SS3's convergence criterion (starter file)
    row = function(program, replicate, measure, value, unit) data.table(program, replicate, measure, value = as.numeric(value), unit)
    runs = rbindlist(lapply(seq_len(reps), function(i) {
        s = res$fit[[i]]$SS3; h = res$se[[i]]$SS3; n = res$nose[[i]]
        o = res$fit[[i]]$opal; e = res$se[[i]]$opal; t = o$time
        o_setup = sum(t[c("opal_setup", "opal_obj", "opal_build", "tape_in_opal_fit")])
        o_fit = sum(t[c("pass1", "pass2", "newton")])
        ev = as.data.table(o$evals)
        s_setup = s$set_up; s_fit = s$finished - s$set_up; s_se = h$total - n$total
        # all years: five yearly quantities (SSB, recruitment, SPR, F, depletion)
        missing = n$n_yearly - h$n_yearly
        s_missing = missing * h$derived$per_quantity
        rbind(
            # time
            row("opal", i, "start R and load packages", t[["start_r"]] + t[["packages"]], "s"),
            row("SS3", i, "set-up", s_setup, "s"), row("opal", i, "set-up", o_setup, "s"),
            row("SS3", i, "optimisation", s_fit, "s"), row("opal", i, "optimisation", o_fit, "s"),
            row("opal", i, "optimisation until gradient < 1e-4", fcoalesce(ev[gradient < tolerance, time][1], if (o$gradient < tolerance) o_fit else NA_real_), "s"),
            row("SS3", i, "optimisation until objective within 0.01 of its end", s$evals[nll < min(nll) + 0.01, time][1], "s"),
            row("opal", i, "optimisation until objective within 0.01 of its end", ev[nll < o$nll + 0.01, time][1], "s"),
            row("SS3", i, "standard errors", s_se + s_missing, "s"), row("opal", i, "standard errors", e$time[["standard_errors"]], "s"),
            row("SS3", i, "total to standard errors", s_setup + s_fit + s_se + s_missing, "s"),
            row("opal", i, "total to standard errors", t[["start_r"]] + t[["packages"]] + o_setup + o_fit + e$time[["standard_errors"]], "s"),
            row("SS3", i, "reports after the fit", s$total - s$finished, "s"), row("opal", i, "checks after the fit", t[["checks"]], "s"),
            # parts
            row("opal", i, paste("part:", c("opal_setup", "opal_obj", "opal_build", "tape in opal_fit", "optimiser, pass 1", "optimiser, pass 2", "Newton steps")),
                t[c("opal_setup", "opal_obj", "opal_build", "tape_in_opal_fit", "pass1", "pass2", "newton")], "s"),
            row("opal", i, paste("part:", c("Hessian", "sdreport")), e$time[c("hessian", "sdreport")], "s"),
            row("SS3", i, paste("part:", c("Hessian", "derived quantities and covariance")), diff(h$se_time) + c(0, s_missing), "s"),
            row("SS3", i, "standard errors: time measured", s_se, "s"), row("SS3", i, "standard errors: one derived quantity", h$derived$per_quantity, "s"),
            # evaluations
            row("SS3", i, "evaluations", nrow(s$evals), "n"), row("opal", i, "evaluations", sum(!is.na(ev$nll)), "n"),
            row("opal", i, "evaluations of the gradient", sum(!is.na(ev$gradient)), "n"),
            # memory
            row("opal", i, "memory: R and packages", o$memory[["packages"]], "MB"),
            row("opal", i, "memory: set-up", o$memory[["set_up"]], "MB"),
            row("SS3", i, "memory: fit", s$memory_fit, "MB"), row("opal", i, "memory: fit", o$memory[["fit"]], "MB"),
            row("SS3", i, "memory: standard errors", h$memory, "MB"), row("opal", i, "memory: standard errors", e$memory[["standard_errors"]], "MB"),
            row("SS3", i, "temporary files: fit", s$disk, "MB"), row("SS3", i, "temporary files: standard errors", h$disk, "MB"))
    }))
    # one evaluation of objective and gradient; SS3: time between two evaluations of a fit
    evaluations = rbindlist(lapply(seq_len(reps), function(i) rbind(
        row("SS3", i, "one evaluation", diff(res$fit[[i]]$SS3$evals$time), "s"), row("opal", i, "one evaluation", res$eval[[i]]$seconds, "s"))))
    lev = unique(c("start R and load packages", "set-up", "optimisation", "optimisation until gradient < 1e-4", "optimisation until objective within 0.01 of its end", "standard errors",
                   "total to standard errors", "reports after the fit", "checks after the fit", "one evaluation", runs$measure))
    summary = rbind(runs, evaluations)[, .(n = .N, median = median(value), min = min(value), max = max(value)), by = .(measure, program, unit)]
    summary = summary[order(match(measure, lev), program != "SS3")]
    # the same solution? The two likelihoods differ by constants: opal_nll is opal's likelihood at both solutions, without its
    # penalty on the harvest rates, which SS3 has in another form
    solutions = rbindlist(lapply(seq_len(reps), function(i) rbindlist(lapply(c("SS3", "opal"), function(k) {
        x = res$fit[[i]][[k]]
        ev = as.data.table(x$evals)
        data.table(program = k, replicate = i, n_par = x$n_par, nll_start = ev[!is.na(nll), nll][1], nll = x$nll, gradient = x$gradient, reached_1e4 = x$gradient < tolerance,
                   criterion = if (k == "SS3") "largest gradient < 1e-4" else "nlminb twice (relative change in the objective 1e-10), up to 3 Newton steps (gradient < 1e-8)",
                   message = if (k == "SS3") "" else x$passes[[2]]$message, b0 = x$b0, ssb_first = x$ssb[1], ssb_last = x$ssb[length(x$ssb)],
                   opal_nll = if (k == "opal") x$nll - x$penalty else if (i == 1L) compare$nll - compare$penalty else NA_real_,
                   opal_penalty = if (k == "opal") x$penalty else if (i == 1L) compare$penalty else NA_real_)
    }))))
    ssb = data.table(label = res$fit[[1]]$SS3$ssb_label, ss3 = unname(res$fit[[1]]$SS3$ssb), opal = res$fit[[1]]$opal$ssb,
                     opal_at_ss3 = compare$ssb, ss3_se = unname(res$se[[1]]$SS3$ssb_se[res$fit[[1]]$SS3$ssb_label]), opal_se = res$se[[1]]$opal$ssb_se)
    traces = rbindlist(lapply(seq_len(reps), function(i) rbindlist(lapply(c("SS3", "opal"), function(k)
        data.table(program = k, replicate = i, as.data.table(res$fit[[i]][[k]]$evals))), fill = TRUE)))
    busy = rbindlist(lapply(list.files(file.path(dir_work, "results"), full.names = TRUE), function(f)
        data.table(run = sub("[.]rds$", "", basename(f)), cores_busy = readRDS(f)$cores_busy)))
    if (any(busy$cores_busy > 1.3)) warning("Other processes were busy: these times are not valid. See `busy`", call. = FALSE)
    cpu = grep("^model name", readLines("/proc/cpuinfo"), value = TRUE)
    s = res$fit[[1]]$opal$session
    machine = data.table(cpu = sub(".*: ", "", cpu[1]), cores = length(cpu), memory_gb = round(as.numeric(gsub("[^0-9]", "", readLines("/proc/meminfo", 1))) / 1024^2, 1),
                         os = s$os, kernel = Sys.info()[["release"]], r = s$r, blas = basename(s$blas), opal = s$opal, rtmb = s$rtmb, tmb = s$tmb,
                         ss3 = res$fit[[1]]$SS3$version, threads = 1L, date = format(Sys.Date()))
    n_derived = res$se[[1]]$SS3$derived$n
    settings = list(ss3_se_years = se_years, ss3_se_estimated = se_years != "all", ss3_derived_measured = n_derived,
                    ss3_derived = n_derived + res$nose[[1]]$n_yearly - res$se[[1]]$SS3$n_yearly,
                    stock = stock, ss3_model = model$ss3, opal_model = "O1", reps = reps, b0_factor = b0_factor, tolerance = tolerance,
                    n_se = c(SS3 = res$se[[1]]$SS3$n_par + n_derived + res$nose[[1]]$n_yearly - res$se[[1]]$SS3$n_yearly, opal = res$se[[1]]$opal$n_se), opal_held = res$se[[1]]$opal$n_held)
    saveRDS(list(summary = summary, runs = runs, evaluations = evaluations, solutions = solutions, ssb = ssb, traces = traces,
                 machine = machine, settings = settings, busy = busy), file_out)
    options(width = 200)
    print(summary, nrows = 200)
    print(solutions[, !c("criterion", "message")])
    print(ssb[, .(largest_difference_pct = 100 * max(abs(opal / ss3 - 1)), opal_at_ss3_pct = 100 * max(abs(opal_at_ss3 / ss3 - 1)))])
    print(machine)
    message("Written: ", file_out)
