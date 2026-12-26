# cost.R <model|alb>: objective, tape and one-start fit with both treatments, new engine
a <- commandArgs(TRUE); suppressMessages({library(opal, lib.loc="/opt/libkept"); library(testthat)}); ns <- asNamespace("opal"); options(opal.quiet=TRUE)
q <- function(x) suppressWarnings(suppressMessages(x))
env <- new.env(parent=ns); for (f in list.files("pkg/tests/testthat","^helper-",full.names=TRUE)) sys.source(f, env)
cf <- if (a[1]=="atlbet") readRDS("bet.rds")[["O3"]] else if (a[1]=="opaka_growth") q(parameter_values(env$walk_config("opakapaka"),"growth_k",estimate=TRUE)) else q(env$walk_config(a[1]))
s <- q(opal_setup(if (a[1]=="atlbet") parameter_values(cf,"B0",init=1e8,upper=1e10) else cf))
e <- q(ns$.opal_engine_inputs(s$config))
if (a[1]=="atlbet") e$parameters$log_B0 <- log(cf$parameters$init[cf$parameters$parameter=="B0"])
cat(a[1], "versions of selectivity_length used:", sum(e$versions$quantity=="selectivity_length"), " bin width/first SD:", diff(e$length_bins$mid[1:2]), "\n")
place <- do.call(rbind, lapply(names(e$parameters), function(n) { m <- e$map[[n]]; lev <- if (is.null(m)) seq_along(e$parameters[[n]]) else as.integer(m)
  k <- which(!is.na(lev) & !duplicated(lev)); k <- k[order(lev[k])]; if (length(k)) data.frame(parameter=n, position=k) }))
i <- match(paste(place$parameter,place$position), paste(e$bounds$parameter,e$bounds$position)); lo <- e$bounds$lower[i]; hi <- e$bounds$upper[i]
out <- list()
for (k in c("averaged","selected")) { e$options$length_within_age <- k
  tb <- system.time(o <- ns$.opal_engine_object(e, ns$.opal_engine_objective, silent=TRUE))[[3]]
  f0 <- o$fn(o$par); o$gr(o$par); n <- max(3, min(200, ceiling(2/max(1e-3,system.time(o$gr(o$par))[[3]]))))
  tg <- system.time(for (j in 1:n) o$gr(o$par*(1+1e-9*j)))[[3]]/n
  w <- ns$.opal_engine(o$env$parList(o$par), e, keep_history=TRUE)
  cat(sprintf("%s %s: start %.4f, build %.2f s, gradient %.2f ms, SB end %.5g\n", a[1], k, f0, tb, 1000*tg, tail(w$spawning_output,1)))
  if (length(a) > 1) { p <- o$par; t <- system.time(for (j in 1:2) {r <- nlminb(p,o$fn,o$gr,lower=lo,upper=hi,control=list(eval.max=5000,iter.max=5000)); p <- r$par})[[3]]
    g <- as.vector(o$gr(p)); g[p<=lo+1e-8|p>=hi-1e-8] <- 0; w <- ns$.opal_engine(o$env$parList(p), e, keep_history=TRUE); sb <- w$spawning_output
    cat(sprintf("%s %s FIT: %.3f, max gradient %.2g, %.1f s, %d iterations; SB0 %.5g, SB end %.5g, depletion %.3f, min cap %.3f; terms %s\n", a[1], k, r$objective, max(abs(g)), t, r$iterations, sb[1], tail(sb,1), tail(sb,1)/tail(w$spawning_output_unfished,1), min(w$cap), paste(names(o$report(p)$objective_terms), round(unlist(o$report(p)$objective_terms),2), collapse=" ")))
    out[[k]] <- list(par=p, obj=r$objective, sb=sb) } }
if (length(out)) saveRDS(out, paste0("fit-",a[1],".rds"))
