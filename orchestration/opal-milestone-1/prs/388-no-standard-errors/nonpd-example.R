suppressMessages(library(RTMB))
H <- matrix(c(4,1,0, 1,2,0.5, 0,0.5,-0.3),3)
o <- MakeADFun(function(p) sum(p$x*(H%*%p$x))/2, list(x=c(0,0,0)), silent=TRUE)
s <- suppressWarnings(sdreport(o, par.fixed=c(x=0,x=0,x=0))); print(eigen(H)$values); print(s$pdHess); print(suppressWarnings(summary(s,"fixed")))
