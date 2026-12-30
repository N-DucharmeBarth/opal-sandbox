# cost.R <model|alb>: objective, tape and one-start fit with both treatments, new engine
a <- commandArgs(TRUE); suppressMessages({library(opal, lib.loc="/opt/libkept"); library(testthat)}); ns <- asNamespace("opal"); options(opal.quiet=TRUE)
q <- function(x) suppressWarnings(suppressMessages(x))
env <- new.env(parent=ns); for (f in list.files("pkg/tests/testthat","^helper-",full.names=TRUE)) sys.source(f, env)
cf <- if (a[1]=="atlbet") readRDS("bet.rds")[["O3"]] else if (a[1]=="alb") readRDS("alb.rds")[["O3"]] else if (a[1]=="opaka_growth") q(parameter_values(env$walk_config("opakapaka"),"growth_k",estimate=TRUE)) else q(env$walk_config(a[1]))
s <- q(opal_setup(if (a[1]=="atlbet") parameter_values(cf,"B0",init=1e8,upper=1e10) else if (a[1]=="alb") parameter_values(cf,"B0",init=1e6,upper=1e8) else cf))
e <- q(ns$.opal_engine_inputs(s$config))
if (a[1] %in% c("atlbet","alb")) e$parameters$log_B0 <- log(cf$parameters$init[cf$parameters$parameter=="B0"])
cat(a[1], "versions of selectivity_length used:", sum(e$versions$quantity=="selectivity_length"), " bin width/first SD:", diff(e$length_bins$mid[1:2]), "\n")
place <- do.call(rbind, lapply(names(e$parameters), function(n) { m <- e$map[[n]]; lev <- if (is.null(m)) seq_along(e$parameters[[n]]) else as.integer(m)
  k <- which(!is.na(lev) & !duplicated(lev)); k <- k[order(lev[k])]; if (length(k)) data.frame(parameter=n, position=k) }))
i <- match(paste(place$parameter,place$position), paste(e$bounds$parameter,e$bounds$position)); lo <- e$bounds$lower[i]; hi <- e$bounds$upper[i]

e$options$length_within_age <- "selected"
o <- ns$.opal_engine_object(e, ns$.opal_engine_objective, silent=TRUE)
x <- readRDS(paste0("fit-",a[1],".rds")); set.seed(as.integer(a[2]))
rates <- function(p) { w <- ns$.opal_engine(o$env$parList(p), e, keep_history=TRUE); r <- e$removals
  by <- split(seq_len(nrow(r)), r$event)
  L <- sapply(by, function(k) max(Reduce(`+`, lapply(k, function(i) w$harvest_rate[i]*w$at_length[[r$selectivity[i]]]))))
  A <- sapply(by, function(k) max(Reduce(`+`, lapply(k, function(i) w$harvest_rate[i]*w$selectivity[[1]][[r$selectivity[i]]]))))
  cat(a[1], sprintf("largest share taken of one length %.3f (events above 1: %d of %d), of one age %.3f\n", max(L), sum(L>1), length(L), max(A)))
  if (a[1]=="alb") print(round(rbind(L=L,A=A)[,L>0.9,drop=FALSE],3)) }
rates(x$selected$par)
# restarts, also from the end point of the other treatment
for (j in 1:3) { p <- if (j==1) x$averaged$par else x$selected$par + rnorm(length(x$selected$par),0,ifelse(grepl("rdev",names(x$selected$par)),.1,.3)); p <- pmin(pmax(p,lo+1e-3),hi-1e-3)
  if (!is.finite(o$fn(p))) {cat("start not finite\n"); next}
  r <- nlminb(p,o$fn,o$gr,lower=lo,upper=hi,control=list(eval.max=5000,iter.max=5000)); w <- ns$.opal_engine(o$env$parList(r$par), e)
  cat(a[1], "restart", j, sprintf("%.3f SB end %.5g\n", r$objective, tail(w$spawning_output,1))) }
if (a[1]=="opal_baseline") { b <- function(q) {l <- ns$.opal_engine(o$env$parList(q),e)$at_length; do.call(cbind, l[!sapply(l,is.null)])}; print(e$length_bins$mid); print(round(b(x$selected$par),2)) }
