# Worker D: condensed compatibility table by block (output/matrix-summary.md); run analyze.R and table.R first.
D <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output"
T <- read.csv(file.path(D, "matrix.csv")); G <- read.csv(file.path(D, "gains.csv"))
M <- readLines(file.path(D, "matrix.md"))[-(1:2)]
T$verdict <- vapply(strsplit(M, " | ", fixed = TRUE), function(z) z[15], "")
out <- c("| block | cells | builds (both purposes) | exact: max rel. (estimation / full) | sparse | gains kept | scalar cap at the cells' infeasible point | verdicts |",
         "|---|---|---|---|---|---|---|---|")
for (b in split(T, paste(T$model, T$state))) {
  g <- G[G$model == b$model[1] & G$state == b$state[1], ]
  sp <- if (b$state[1] == "random") sprintf("nnz %s in all cells (= reference)", paste(unique(sub("nnz (\\d+).*", "\\1", b$sparse)), collapse = ", ")) else "(deterministic)"
  cb <- b[b$catch != "pope", ]
  tv <- table(b$verdict)
  out <- c(out, sprintf("| %s, %s | %d | %d/%d | %.1e / %.1e | %s | %d/%d | finite in %d/%d | %s |", b$model[1], b$state[1], nrow(b),
    sum(b$builds), nrow(b), max(pmax(b$ex_fn, b$ex_gr), na.rm = TRUE), max(pmax(b$exfull_fn, b$exfull_gr), na.rm = TRUE), sp,
    sum(g$kept), nrow(g), sum(grepl("^finite", cb$cap)), nrow(cb), paste(names(tv), tv, sep = " ", collapse = ", ")))
}
writeLines(out, file.path(D, "matrix-summary.md")); cat(out, sep = "\n")
