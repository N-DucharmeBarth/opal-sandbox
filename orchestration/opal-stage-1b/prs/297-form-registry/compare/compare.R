#   Rscript --no-init-file compare.R <before.rds> <after.rds>
# identical() on every capture, with no tolerance. Exit status 1 when any differs.
args <- commandArgs(trailingOnly = TRUE)
a <- readRDS(args[[1]])
b <- readRDS(args[[2]])
stopifnot(identical(names(a), names(b)))
same <- vapply(names(a), function(n) identical(a[[n]], b[[n]]), NA)
cat(sum(same), "of", length(same), "captures identical\n")
for (n in utils::head(names(a)[!same], 20L)) {
  cat("--", n, "\n")
  print(utils::head(all.equal(a[[n]], b[[n]], tolerance = 0), 5L))
}
quit(status = as.integer(!all(same)))
