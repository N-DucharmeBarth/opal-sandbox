# #320 epo-bet, step 2 prep: rebuild the stored O2's default start and its legacy object
# by running the sandbox converter (case-studies/epo-bet/scripts/02-...r) up to the
# construction of `o2` (line 379), then saving what the refit needs. The converter's own
# O1 fit is read from the stored cache (no refit). Output: $EPO320_TMP/prep.rds (default /tmp/epo320).
# Run: R --no-init-file -f 02a-reconstruct-o2-start.R   (a few minutes)
.libPaths(c(Sys.getenv("OPAL_LIB", "/opt/opal-320-lib"), .libPaths()))
root = "/home/user/opal-sandbox"; tmp = Sys.getenv("EPO320_TMP", "/tmp/epo320"); dir.create(tmp, FALSE, TRUE)
src = readLines(file.path(root, "case-studies/epo-bet/scripts/02-convert-fit-epo-bet-opal.r"))
src = src[1:379]
src = sub("proj_dir  = this.path::this.proj()", sprintf("proj_dir = \"%s\"", root), src, fixed = TRUE)
stopifnot(any(grepl(root, src, fixed = TRUE)))
Sys.setenv(EPO_BET_REFIT = "false")
eval(parse(text = src), envir = globalenv())
# o2: legacy opal_obj at the default start, with the converter's bounds and map
prep = list(o2 = o2, fit_fn_src = deparse(fit_opal), opal_sha = utils::packageDescription("opal")$RemoteSha)
saveRDS(list(o2 = o2, p_start = o2$parameters, map = o2$map, bounds = o2$bounds, data = o2$data), file.path(tmp, "prep.rds"))
cat("saved", file.path(tmp, "prep.rds"), "\n")
