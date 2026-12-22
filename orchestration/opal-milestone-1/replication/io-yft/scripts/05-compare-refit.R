# Step 2 (continued): the refit against the stored fit - derived quantities and checks.
source(file.path(this.path::this.dir(), "00-common.R"))
work = Sys.getenv("WORK_DIR", "/home/user/work320")
rows = list(); chk = list()
for (id in names(stored_fits)) {
  s = load_stored(id); r = opal_read(file.path(work, paste0(id, "-refit.rds")))
  a = opal_report(s); b = opal_report(r)
  rel = function(u, v) { u = as.numeric(u); v = as.numeric(v); max(abs(u - v) / pmax(abs(u), 1e-300)) }
  rec = function(rep) apply(rep$number_ysa, 1, function(m) if (length(dim(m))) m[1] else m)
  nm = c("spawning_biomass_y", "static_depletion_y", "dynamic_depletion_y", "hrate_ysa", "catch_pred_ysf", "cpue_pred")
  rows[[id]] = data.table(fit = id, quantity = c(nm, "recruits_y", "B0", "R0"),
    max_rel_diff = c(sapply(nm, function(n) rel(a[[n]], b[[n]])),
                     rel(a$number_ysa[, , 1], b$number_ysa[, , 1]), rel(a$B0, b$B0), rel(a$R0, b$R0)))
  chk[[id]] = data.table(fit = id,
    stored_status = s$validation$fit$metrics$status, refit_status = r$validation$fit$metrics$status,
    stored_passes = isTRUE(s$validation$fit$passes), refit_passes = isTRUE(r$validation$fit$passes),
    stored_max_grad = s$validation$fit$metrics$max_gradient, refit_max_grad = r$validation$fit$metrics$max_gradient,
    stored_posdef = isTRUE(s$validation$fit$metrics$positive_hessian), refit_posdef = isTRUE(r$validation$fit$metrics$positive_hessian),
    stored_check_version = s$validation$fit$version, refit_check_version = r$validation$fit$version,
    B0 = a$B0, terminal_ssb = tail(a$spawning_biomass_y, 1), terminal_depletion = tail(a$static_depletion_y, 1))
}
fwrite(rbindlist(rows), file.path(out_dir, "05-refit-vs-stored-derived.csv"))
fwrite(rbindlist(chk), file.path(out_dir, "05-refit-vs-stored-check.csv"))
print(rbindlist(rows)); print(rbindlist(chk))
