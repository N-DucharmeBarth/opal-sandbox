# Step 2: refit each stored fit through opal_setup(), from the stored START values
# (x$parameters), with the 0.2.0 recipe of the case study: opal_fit(n_passes = 2),
# Newton polish (ss3_newton_polish), opal_attach_fit(), opal_check().
# Usage: Rscript 02-refit.R <F1_C2|F2_AGESF>
# Fits are saved to WORK_DIR (not committed); tables go to results/.
source(file.path(this.path::this.dir(), "00-common.R"))
source(file.path(root, "shared/ss3-to-opal/ss3-fit-tools.R"))
id = commandArgs(TRUE)[1]; stopifnot(id %in% names(stored_fits))
work = Sys.getenv("WORK_DIR", "/home/user/work320"); dir.create(work, FALSE, TRUE)
x = load_stored(id)

cfg = opal_from_legacy(x$data, calendar, x$parameters, x$map, bounds = x$bounds,
                       random = x$random, phases = x$phases)
setup = opal_setup(cfg)
start = suppressWarnings(opal_obj(setup, control = x$control))
r0 = suppressWarnings(opal_rtmb(start))
cat("start objective", r0$fn(r0$par), "\n")
t0 = proc.time()[["elapsed"]]
fit = opal_fit(start, n_passes = 2L, check = FALSE)
obj = opal_rtmb(fit, fresh = TRUE)
pol = ss3_newton_polish(obj, fit$fit$opt$par)
opt = fit$fit$opt
opt$par = setNames(pol$par, names(opt$par)); opt$objective = pol$objective
fit = opal_attach_fit(fit, opt, check = TRUE, check_args = list(gradient_tolerance = 1e-4))
secs = proc.time()[["elapsed"]] - t0
opal_save(fit, file.path(work, paste0(id, "-refit.rds")), compress = "xz", overwrite = TRUE)
chk = fit$validation$fit
cat("refit objective", opt$objective, "max grad", pol$max_gradient, "secs", secs, "\n")
fwrite(data.table(fit = id, n_par = length(opt$par), objective_start = r0$fn(r0$par),
  objective_stored = x$fit$opt$objective, objective_refit = opt$objective,
  objective_diff = opt$objective - x$fit$opt$objective,
  max_gradient_refit = pol$max_gradient, newton_steps = pol$steps,
  max_abs_par_diff = max(abs(opt$par - x$fit$opt$par)),
  check_passes = isTRUE(chk$passes), check_status = paste(chk$status, collapse = ";"),
  positive_hessian = isTRUE(chk$metrics$positive_hessian), seconds = secs),
  file.path(out_dir, paste0("02-refit-summary-", id, ".csv")))
saveRDS(list(check = chk, session = sessionInfo()$R.version$version.string,
             opal = as.character(packageVersion("opal"))), file.path(work, paste0(id, "-check.rds")))
