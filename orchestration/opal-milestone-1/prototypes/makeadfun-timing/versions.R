# R and dependency versions seen by each opal library.
args <- commandArgs(TRUE)
for (lib in args) {
  v <- callr::r(function(lib) {
    .libPaths(c(lib, .libPaths()))
    p <- c("opal", "RTMB", "TMB", "Matrix", "RcppEigen", "Rcpp", "bench")
    c(R = R.version.string, sapply(p, function(x) as.character(packageVersion(x))),
      opal_sha = basename(lib), opal_path = find.package("opal"))
  }, args = list(lib))
  print(v)
}
