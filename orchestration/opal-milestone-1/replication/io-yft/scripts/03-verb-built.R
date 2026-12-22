# Step 3: verb-built configuration of fit C2 (F1). Runs the Part 2 chunks of
# opal's dev/vignettes/io-yft-matches-0.2.0.qmd (the verbs and table edits that
# build C2 from io_yft_obs), up to the objective and the likelihood terms, on this
# opal build. The chunks are extracted with knitr::purl(); nothing is changed.
# Output: results/03-verb-built-objective.csv, 03-verb-built-terms.csv
source(file.path(this.path::this.dir(), "00-common.R"))
qmd = file.path(Sys.getenv("OPAL_SRC", "/home/user/opal"), "dev/vignettes/io-yft-matches-0.2.0.qmd")
tmp = tempfile(fileext = ".R"); suppressMessages(knitr::purl(qmd, tmp, quiet = TRUE, documentation = 1))
code = readLines(tmp)
# the article reads its cached refits from the package (cache); keep that line.
# Stop before the refit/"unchanged" chunks, which read the cache only.
stop_at = grep("#\\| label: c2-refit", code)[1]
code = code[seq_len(stop_at - 1)]
env = new.env(); library(opal)
suppressWarnings(suppressMessages(eval(parse(text = code), env)))
with(env, {
  tab = data.table(quantity = names(objectives), value = as.numeric(objectives))
  fwrite(tab, file.path(out_dir, "03-verb-built-objective.csv"))
  tt = data.table(term = terms, verb_built = sapply(terms, function(n) sum(r_new[[n]])),
                  legacy_reference = sapply(terms, function(n) sum(r_leg[[n]])))
  tt[, abs_diff := abs(verb_built - legacy_reference)]
  fwrite(tt, file.path(out_dir, "03-verb-built-terms.csv"))
  print(tab, digits = 12); print(tt)
  # gradient of the verb-built model at the stored estimates, against the 0.2.0 reference
  g_new = as.numeric(obj2$gr(obj2$par)); g_leg = as.numeric(legacy$gr(legacy$par))
  cat("n par new/legacy:", length(obj2$par), length(legacy$par), "\n")
  cat("max |gr| new:", max(abs(g_new)), " legacy:", max(abs(g_leg)), "\n")
  cat("max |gr_new - gr_legacy|:", max(abs(g_new - g_leg)), "\n")
  cat("names equal:", identical(names(obj2$par), names(legacy$par)), " cor(gr):", cor(g_new, g_leg), "\n")
  cat("argmax new:", names(obj2$par)[which.max(abs(g_new))], which.max(abs(g_new)),
      " legacy:", names(legacy$par)[which.max(abs(g_leg))], which.max(abs(g_leg)), "\n")
  cat("sorted |gr| equal (tol 1e-9):", isTRUE(all.equal(sort(abs(g_new)), sort(abs(g_leg)), tolerance = 1e-9)), "\n")
  gl = data.table(param = names(obj2$par), gr_new = g_new, gr_legacy = g_leg)
  fwrite(gl, file.path(out_dir, "03-verb-built-gradients.csv"))
  print(gl[order(-abs(gr_new - gr_legacy))][1:5])
  cat("objective new + tau prior - legacy:", objectives["new"] + tau_prior - objectives["legacy_reference"], "\n")
})
