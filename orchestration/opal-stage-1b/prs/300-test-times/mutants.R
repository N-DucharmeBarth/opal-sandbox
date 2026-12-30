# Deliberate errors against the long (old) and short (new) versions of six tests of #300.
# Rscript --no-init-file mutants.R <old checkout> <new checkout> <list in mutant-list.R> [names]
# R/ of the two is the same; the functions are changed in memory.
arg <- commandArgs(TRUE)
suppressMessages(pkgload::load_all(arg[1], quiet = TRUE, helpers = FALSE))
library(testthat)
ns <- asNamespace("opal")
pkg <- as.environment("package:opal")
here <- dirname(sub("--file=", "", grep("--file=", commandArgs(), value = TRUE)))
put <- function(name, value) for (e in list(ns, pkg)) if (exists(name, e, inherits = FALSE)) {
  if (bindingIsLocked(name, e)) unlockBinding(name, e)
  assign(name, value, e)
}
# `...`: name of a function, then pairs of text to replace in it (as deparsed, blanks ignored) and
# its replacement; each has to occur once.
edit <- function(name, ...) {
  pair <- c(...)
  text <- paste(deparse(get(name, ns), width.cutoff = 500L), collapse = "\n")
  for (k in seq(1, length(pair), 2)) {
    n <- length(gregexpr(pair[k], text, fixed = TRUE)[[1]])
    if (!grepl(pair[k], text, fixed = TRUE) || n != 1L) stop(name, ": '", pair[k], "' is there ", n, " times")
    text <- sub(pair[k], pair[k + 1], text, fixed = TRUE)
  }
  put(name, eval(parse(text = text), ns))
}
state <- new.env()
assign("mutant_state", state, globalenv())
source(file.path(here, "mutant-list.R"))
set <- sets[[arg[3]]]
only <- arg[-(1:3)]
run <- function(dir) {
  env <- new.env(parent = globalenv())
  for (h in list.files(file.path(dir, "tests/testthat"), "^helper", full.names = TRUE)) sys.source(h, env)
  count <- c(0, 0)
  first <- ""
  for (e in parse(file.path(dir, "tests/testthat", set$file))) {
    d <- paste(deparse(e), collapse = " ")
    if (!grepl("^test_that", d)) eval(e, env) else if (grepl(set$test, d, fixed = TRUE)) {
      rm(list = ls(state), envir = state)
      time <- system.time(withCallingHandlers(
        tryCatch(suppressMessages(suppressWarnings(eval(e[[3]], new.env(parent = env)))),
                 error = function(err) { count[2] <<- count[2] + 1; first <<- paste("error:", conditionMessage(err)) }),
        expectation = function(x) {
          bad <- !inherits(x, "expectation_success")
          if (bad && first == "") first <<- conditionMessage(x)
          count <<- count + c(1, bad)
          invokeRestart("continue_test")
        }))[3]
    }
  }
  sprintf("%s (%d of %d, %.0f s) %s", if (count[2]) "NOTICED" else "passes", count[2], count[1], time,
          substr(gsub("\\s+", " ", first), 1, 90))
}
saved <- mget(unique(unlist(lapply(set$mutants, attr, "of"))), envir = ns)
for (m in if (length(only)) only else names(set$mutants)) {
  for (dir in unique(arg[1:2])) {
    for (n in names(saved)) put(n, saved[[n]])
    if (!is.null(set$always)) set$always()
    set$mutants[[m]]()
    cat(sprintf("%-22s %s: %s\n", m, sub(".*tt-", "", dir), run(dir)))
  }
}
