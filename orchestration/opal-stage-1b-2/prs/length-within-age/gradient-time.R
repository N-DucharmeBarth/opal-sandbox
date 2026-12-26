# Gradient time and tape, "average" against "selected", default preset, interleaved in one process on a free machine
m <- commandArgs(TRUE)[1]; suppressMessages({library(opal, lib.loc="/opt/liblwa"); library(testthat)}); ns <- asNamespace("opal"); options(opal.quiet=TRUE); q <- function(x) suppressWarnings(suppressMessages(x))
env <- new.env(parent=ns); for (f in list.files("/home/user/opal-lwa/tests/testthat","^helper-",full.names=TRUE)) sys.source(f, env)
cf <- if (m %in% c("alb","bet")) readRDS(sprintf("/tmp/claude-0/s/001378285473/scratchpad/iccat/%s.rds", m))[["O3"]] else q(env$walk_config(m))
if (m %in% c("alb","bet")) { k <- cf$parameters$parameter=="B0"; cf <- parameter_values(cf,"B0",init=cf$parameters$init[k]*3,upper=1e12) }
i <- cf$settings$setting=="preset"; if (any(i)) cf$settings$value[[which(i)]] <- "default"
e <- q(ns$.opal_engine_inputs(cf)); stopifnot(e$options$penalty_reads=="largest_rate")
o <- lapply(c(average="average",selected="selected"), function(k) {e$options$length_within_age <- k; ns$.opal_engine_object(e, ns$.opal_engine_objective, silent=TRUE)})
for (x in o) for (j in 1:3) x$gr(x$par)
one <- system.time(o[[1]]$gr(o[[1]]$par))[[3]]; n <- max(3, ceiling(0.4/max(one,5e-4)))
t <- replicate(11, sapply(o, function(x) system.time(for (j in 1:n) x$gr(x$par*(1+1e-10*j)))[[3]]/n*1000))
r <- t["selected",]/t["average",]
cat(sprintf("%s: average %.2f ms, selected %.2f ms, ratio %.3f (range of 11: %.3f to %.3f)\n", m, median(t[1,]), median(t[2,]), median(r), min(r), max(r)))
