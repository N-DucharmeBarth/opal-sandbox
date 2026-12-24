suppressMessages(library(RTMB))
z <- c(0,1,-2,3.5,-5,5,6,8,9,12,20,30,-12,-30); y <- 0.2*z
f <- function(p){ y <- OBS(y); -sum(dnorm(y, p$m+p$u, 0.2, log=TRUE)) - dnorm(p$u,0,1e-4,log=TRUE)-dnorm(p$m,0,1e-4,log=TRUE) }
o <- MakeADFun(f, list(m=0,u=0), random="u", silent=TRUE); invisible(o$fn())
r <- suppressWarnings(oneStepPredict(o, observation.name="y", method="cdf", discrete=FALSE, trace=FALSE)); print(names(r))
L <- r$nlcdf.lower; U <- r$nlcdf.upper; m <- pmin(L,U); logF <- -(L-m)-log(exp(-(L-m))+exp(-(U-m))); logS <- -(U-m)-log(exp(-(L-m))+exp(-(U-m)))
own <- ifelse(L<U, qnorm(logF,log.p=TRUE), -qnorm(logS,log.p=TRUE))
print(round(rbind(exact=z, cdf=r$residual, both_tails=own),3))
