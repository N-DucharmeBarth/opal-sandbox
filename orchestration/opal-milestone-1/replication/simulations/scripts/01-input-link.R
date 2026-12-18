# A. Input link. Reruns simulations/timing/01-om-inputs.r and simulations/selectivity/01-om-inputs.r
# (the only place the studies call opal: opal_read(), check_opal_contract(), opal_rtmb()) and
# compares the regenerated om-inputs.rds with the stored ones. The stored files are restored afterwards.
source(file.path(this.path::this.dir(), "00-common.R"))
cat("opal", as.character(packageVersion("opal")), " RemoteSha:", as.character(packageDescription("opal")$RemoteSha), "\n")
fit = opal_read(path_c2)
chk = tryCatch({check_opal_contract(fit, path_c2); "pass"}, error = function(e) conditionMessage(e))
cat("check_opal_contract:", chk, "\n")
res = list()
for (st in c("timing", "selectivity")) {
  f = file.path(proj_dir, "simulations", st, "data", "om-inputs.rds")
  old = readRDS(f); bak = tempfile(fileext = ".rds"); file.copy(f, bak)
  rc = system2("Rscript", c("--no-init-file", shQuote(file.path(proj_dir, "simulations", st, "01-om-inputs.r"))),
               env = paste0("R_LIBS=", lib), stdout = TRUE, stderr = TRUE)
  new = readRDS(f); file.copy(bak, f, overwrite = TRUE)   # restore
  cat("\n==", st, "\n", tail(rc, 6), sep = "\n")
  ae = all.equal(old, new, tolerance = 0)
  res[[st]] = data.frame(study = st, identical = identical(old, new),
      all_equal_tol0 = isTRUE(ae), n_differences = if (isTRUE(ae)) 0L else length(ae),
      first_difference = if (isTRUE(ae)) "" else ae[1])
}
res = do.call(rbind, res); res$contract_check = chk
print(res); write.csv(res, file.path(out_dir, "01-input-link.csv"), row.names = FALSE)

# Detail of the timing differences (relative, per component), written to results/01-input-link-detail.csv.
f = file.path(proj_dir, "simulations", "timing", "data", "om-inputs.rds")
old = readRDS(f); bak = tempfile(fileext = ".rds"); file.copy(f, bak)
invisible(system2("Rscript", c("--no-init-file", shQuote(file.path(proj_dir, "simulations", "timing", "01-om-inputs.r"))),
                  env = paste0("R_LIBS=", lib), stdout = TRUE, stderr = TRUE))
new = readRDS(f); file.copy(bak, f, overwrite = TRUE)
flat = function(x, pre = "") if (is.list(x)) do.call(c, Map(flat, x, paste0(pre, if (nzchar(pre)) "$", names(x)))) else setNames(list(x), pre)
a = flat(old); b = flat(new)
det = do.call(rbind, lapply(names(a), function(n) {
  x = a[[n]]; y = b[[n]]
  if (is.numeric(x)) data.frame(component = n, identical = identical(x, y),
      max_abs_diff = max(abs(x - y)), max_rel_diff = max(abs(x - y) / pmax(abs(x), 1e-300)))
  else data.frame(component = n, identical = identical(x, y), max_abs_diff = NA, max_rel_diff = NA) }))
det = det[!det$identical, ]; print(det); write.csv(det, file.path(out_dir, "01-input-link-detail.csv"), row.names = FALSE)
