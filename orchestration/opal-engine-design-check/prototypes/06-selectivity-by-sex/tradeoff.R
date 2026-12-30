# How close can one curve at length come when it may miss both targets a little? A SKETCH.
# Loss of log-likelihood in the lengths by sex against the largest difference in selectivity at
# age, for one curve at length and a free value at every age and sex. Needs RTMB; run in this
# folder: Rscript --no-init-file tradeoff.R (10 s). Results: README.md, last section.
library(RTMB); x <- readRDS("bsh-extract.rds")
na <- length(x$ages); nl <- length(x$lengths); key <- x$key
num <- function(y) sapply(x$numbers, function(m) m[as.character(y), ])
for (nm in c("F7_JPN_ENY_DP","F4_JPN_KK_SH","F1_MEX","F9_JPN_LG_MESH_LATE")) { i <- match(nm, x$names)
s <- x$samples[x$samples$Fleet == x$fleets[i], ]; yrs <- sort(unique(s$Yr)); c0 <- sapply(1:2, function(g) x$curve[[i]][[g]][length(yrs), ])
w <- s$Nsamp_adj[match(yrs, s$Yr)]; N <- Reduce(`+`, Map(function(y,w) w*num(y), yrs, w))/sum(w); n <- sum(s$Nsamp_adj)
tgt <- sapply(1:2, function(g) as.vector(key[,,g]%*%N[,g])*c0[,g]); p <- tgt/sum(tgt); S0 <- sapply(1:2, function(g) as.vector(t(key[,,g])%*%c0[,g])); S0 <- S0/max(S0)
K1 <- key[,,1]; K2 <- key[,,2]; par <- list(lc=log(pmax(c0[,2],1e-4)), la=matrix(0,na,2)); 
for (lam in c(1e5,1e3,100,10,1)) { f <- function(q) { cc <- exp(q$lc); a <- exp(q$la)
  y1 <- as.vector(K1%*%(N[,1]*a[,1]))*cc; y2 <- as.vector(K2%*%(N[,2]*a[,2]))*cc; tot <- sum(y1)+sum(y2)
  l <- sum(p[,1]*(log(p[,1]+1e-12)-log(y1/tot+1e-12)))+sum(p[,2]*(log(p[,2]+1e-12)-log(y2/tot+1e-12)))
  S1 <- as.vector(t(K1)%*%cc)*a[,1]; S2 <- as.vector(t(K2)%*%cc)*a[,2]; REPORT(l); REPORT(S1); REPORT(S2)
  n*l + lam*(sum((S1-S0[,1])^2)+sum((S2-S0[,2])^2)) + 1e-6*sum(q$lc^2) }
 o <- MakeADFun(f, par, silent=TRUE); z <- nlminb(o$par, o$fn, o$gr, control=list(eval.max=5000,iter.max=5000)); r <- o$report(o$env$last.par.best); par <- o$env$parList(o$env$last.par.best)
 cat(sprintf("%-20s lam %7g loss %.2f  max diff sel-at-age %.3f\n", nm, lam, n*r$l, max(abs(cbind(r$S1,r$S2)-S0)))) } }
