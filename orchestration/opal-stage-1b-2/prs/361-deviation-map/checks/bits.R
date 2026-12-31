# objective, gradient and report of every bundled model on both presets, at the start and at a moved point
suppressMessages(library(opal)); library(testthat); out <- commandArgs(TRUE)[1]
ns <- asNamespace("opal"); e <- new.env(parent = ns)
for (f in list.files("/home/user/opal/tests/testthat", "^helper", full.names = TRUE)) try(sys.source(f, e, chdir = TRUE), silent = TRUE)
q <- function(x) suppressMessages(suppressWarnings(x)); res <- list()
for (m in c("opakapaka", "io_yft", "opal_baseline", "wcpo_bet")) for (preset in c("legacy", "standard")) {
  cfg <- q(e$walk_config(m)); if (preset != "legacy") cfg$settings$value[[which(cfg$settings$setting == "preset")]] <- "default"
  r <- tryCatch({ x <- q(opal_obj(q(opal_setup(cfg, engine = "event_walk")))); o <- opal_rtmb(x); p <- o$par; set.seed(1); p2 <- p + 0.02 * rnorm(length(p)); lapply(list(p, p2), function(p) list(fn = o$fn(p), gr = as.vector(o$gr(p)), terms = unlist(o$report(p)$objective_terms))) }, error = function(e) conditionMessage(e))
  res[[paste(m, preset)]] <- r; cat(m, preset, if (is.character(r)) substr(r, 1, 300) else format(c(r[[1]]$fn, r[[2]]$fn), digits = 12), "\n") }
saveRDS(res, out)
