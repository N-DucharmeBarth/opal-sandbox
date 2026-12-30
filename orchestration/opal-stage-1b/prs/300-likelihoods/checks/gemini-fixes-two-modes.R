# S9 of review.md: two solutions for the random effect. Multinomial, SD of u 0.3.
# Rscript --no-init-file gemini-fixes-two-modes.R
code <- readLines(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(), value = TRUE))),
                            "gemini-fixes-sweep.R"))
eval(parse(text = code[seq_len(grep("^if \\(length\\(arg\\)\\) \\{", code) - 1L)]))
samples <- list(
list(x = c(0, 0, 120, 0), n = 120, base = c(-0.6671, -0.7644, 
0.1949, -0.1087), load = c(-0.5967, -0.3838, 0.05341, -0.1246
), distribution = "dirichlet_multinomial", theta = 0.06651, sd = 0.3, stock = FALSE),
list(x = c(41, 258, 1), n = 300, base = c(-0.2007, 0.1901, -2.004
), load = c(5.083, 8.524, -4.625), distribution = "multinomial", 
    theta = 0.06651, sd = 0.3, stock = FALSE))
for (full in c(FALSE, TRUE)) {
  r <- shown(samples, 0.3, full = full)
  r <- r[r$record == 2 & r$bin == 2, ]
  cat(if (full) "sum with exp(650):" else "as it is:        ", middle(r$below, r$at, r$above), "\n")
}
e <- exact(samples, 0.3)
cat("exact:           ", e$exact[e$record == 2 & e$bin == 2], "\n")
