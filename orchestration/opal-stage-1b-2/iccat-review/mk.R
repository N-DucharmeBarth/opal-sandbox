# definitions of script 04 of a case study up to the first evaluation, on the library with the new engine
a <- commandArgs(TRUE); src <- readLines(a[1]); stop_at <- grep(a[2], src, fixed = TRUE)[1]
src <- src[seq_len(stop_at - 1)]
src <- src[!grepl('stopifnot(packageVersion("opal")', src, fixed = TRUE)]
src <- sub("this.path::this.proj()", '"/tmp/claude-0/s/001378285473/scratchpad/iccat/wt"', src, fixed = TRUE)
f <- tempfile(fileext = ".R"); writeLines(src, f); source(f)
saveRDS(cfgs, a[3]); print(names(cfgs)); print(packageVersion("opal"))
