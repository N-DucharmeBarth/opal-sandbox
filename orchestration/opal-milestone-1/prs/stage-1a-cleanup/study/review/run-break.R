# Paths as used in the review: opal 59bd47ab checked out in /home/user/old and installed in /tmp/lo,
# 0fe438aa in /home/user/opal and /tmp/ln; run-break.R and breaks.R copied to /tmp/w (breaks.R by that name).
# args: old|new  file  desc-regex("" all)  order(fwd|rev)  break(or none) out
a <- commandArgs(TRUE); v <- a[1]; f <- a[2]; rx <- a[3]; ord <- a[4]; br <- a[5]; out <- a[6]
lib <- if (v == "old") "/tmp/lo" else "/tmp/ln"; src <- if (v == "old") "/home/user/old" else "/home/user/opal"
Sys.setenv(NOT_CRAN = "true"); .libPaths(c(lib, .libPaths()))
suppressMessages({library(testthat); library(opal, lib.loc = lib)})
if (br != "none") {
  B <- local({source("/tmp/w/breaks.R", local = TRUE); breaks})[[br]]; ns <- asNamespace("opal")
  for (b in B) {
    txt <- paste(readLines(file.path(src, "R", b$file)), collapse = "\n")
    n <- lengths(regmatches(txt, gregexpr(b$old, txt, fixed = TRUE)))
    if (n != (if (is.null(b$n)) 1L else b$n)) stop("BREAK ", br, ": matches ", n)
    txt <- gsub(b$old, b$new, txt, fixed = TRUE)
    e <- new.env(parent = ns); ex <- parse(text = txt, keep.source = FALSE)
    for (x in ex) if (is.call(x) && as.character(x[[1]]) %in% c("<-", "=") && is.name(x[[2]]) && as.character(x[[2]]) == b$fun) {
      g <- eval(x[[3]], ns); unlockBinding(b$fun, ns); assign(b$fun, g, ns)
      if (b$fun %in% ls("package:opal")) { pe <- as.environment("package:opal"); unlockBinding(b$fun, pe); assign(b$fun, g, pe) }
      done <- TRUE }
    stopifnot(done); rm(done)
  }
}
td <- tempfile("tt"); dir.create(td); invisible(file.copy(list.files(file.path(src, "tests/testthat"), full.names = TRUE), td, recursive = TRUE))
p <- file.path(td, f); ex <- parse(p, keep.source = TRUE); s <- vapply(attr(ex, "srcref"), function(z) paste(as.character(z), collapse = "\n"), "")
is_t <- vapply(ex, function(x) is.call(x) && identical(x[[1]], quote(test_that)), NA)
ds <- vapply(ex[is_t], function(x) as.character(x[[2]]), "")
T <- s[is_t][grepl(rx, ds, perl = TRUE)]; if (ord == "rev") T <- rev(T)
writeLines(c(s[!is_t], T), p)
t0 <- proc.time()[[3]]
invisible(capture.output(r <- as.data.frame(test_file(p, package = "opal", load_package = "installed", reporter = "silent", stop_on_failure = FALSE))))
el <- proc.time()[[3]] - t0
r$v <- v; r$br <- br; saveRDS(r, paste0(out, ".rds"))
cat(sprintf("%-22s %-3s %-4s %-32s tests %2d exp %3d FAIL %2d ERR %d SKIP %d WARN %d  %.0fs peak %.0fMB\n", br, v, ord, f, nrow(r), sum(r$nb), sum(r$failed), sum(r$error), sum(r$skipped), sum(r$warning), el, sum(gc()[, 6])))
bad <- r[r$failed > 0 | r$error, ]; if (nrow(bad)) cat(paste0("     ", substr(bad$test, 1, 80), " [", bad$failed, if (any(bad$error)) paste0("/err ", bad$error), "]\n"), sep = "")
