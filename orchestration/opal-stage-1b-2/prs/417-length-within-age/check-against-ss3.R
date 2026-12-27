a <- commandArgs(TRUE)[1]; suppressMessages(library(opal, lib.loc="/opt/liblwa")); ns <- asNamespace("opal"); options(opal.quiet=TRUE); q <- function(x) suppressWarnings(suppressMessages(x))
cf <- readRDS(if (a=="alb") "alb.rds" else "bet.rds")[["O3"]]; b0 <- cf$parameters$init[cf$parameters$parameter=="B0"]
s <- q(opal_setup(parameter_values(cf,"B0",init=b0*100,upper=1e12))); e <- q(ns$.opal_engine_inputs(s$config)); e$parameters$log_B0 <- log(b0); print(e$options$length_within_age)
cc <- readRDS(sprintf("wt/case-studies/%s/vignettes/data/%s-ss3-bridge-cache.rds", c(alb="satl-alb",bet="atl-bet")[a], c(alb="satl-alb",bet="atl-bet")[a]))
o4 <- readRDS(sprintf("wt/case-studies/%s/vignettes/data/%s-opal-cache.rds", c(alb="satl-alb",bet="atl-bet")[a], c(alb="satl-alb",bet="atl-bet")[a]))
k <- if (a=="alb") 69 else 293
w <- ns$.opal_engine(e$parameters, e); cat(a, "at SS3's estimates:", w$spawning_output[k], "\n"); print(unique(as.data.frame(o4$o0_length)[,grep("ssb|model",names(o4$o0_length))]))
o <- ns$.opal_engine_object(e, ns$.opal_engine_objective, silent=TRUE)
place <- do.call(rbind, lapply(names(e$parameters), function(n) { m <- e$map[[n]]; lev <- if (is.null(m)) seq_along(e$parameters[[n]]) else as.integer(m); k <- which(!is.na(lev) & !duplicated(lev)); k <- k[order(lev[k])]; if (length(k)) data.frame(parameter=n, position=k) }))
i <- match(paste(place$parameter,place$position), paste(e$bounds$parameter,e$bounds$position)); lo <- e$bounds$lower[i]; hi <- e$bounds$upper[i]
p <- o$par; for (j in 1:2) {r <- nlminb(p,o$fn,o$gr,lower=lo,upper=hi,control=list(eval.max=5000,iter.max=5000)); p <- r$par}
g <- as.vector(o$gr(p)); g[p<=lo+1e-8|p>=hi-1e-8] <- 0
cat(a, "fitted:", ns$.opal_engine(o$env$parList(p), e)$spawning_output[k], "objective", r$objective, "gradient", max(abs(g)), "\n")
