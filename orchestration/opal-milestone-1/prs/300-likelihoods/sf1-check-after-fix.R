library(testthat); suppressMessages(pkgload::load_all("/home/user/opal-300",quiet=TRUE)); e <- environment()
x <- parse("/home/user/opal-300/tests/testthat/test-engine-predict.R")
for (i in x) if (is.call(i) && identical(i[[1]],quote(`<-`)) && is.call(i[[3]]) && identical(i[[3]][[1]],quote(`function`))) eval(i, e)
environment(predict_model) <- environment(predict_table) <- list2env(as.list(e), parent=asNamespace("opal"))
show <- function(m,r) print(within(r[r$record==2,c("bin","residual","include","reason")], residual<-round(residual,4)), row.names=FALSE)
n2 <- function(u,i) { "c" <- RTMB::ADoverload("c"); o <- 1+0*u; switch(i, c(exp(u),o,o), c(exp(11*u),o,o), c(o,exp(-u),exp(-u))) }
cat("count case\n"); for (s in 1:3) { m <- predict_model(rbind(c(970,15,15),c(90,0,10),c(30,485,485)), c("multinomial","dirichlet_multinomial","multinomial"),1,3,NULL,numbers=n2); set.seed(s); r <- predict_table(m); set.seed(s); u<-runif(6); show(m,r); cat("exact for bin 2 with P(X=0)=0.5:", qnorm(0.5*u), "\n") }
n1 <- function(u,i) { "c" <- RTMB::ADoverload("c"); o <- 1+0*u; if (i==2) c(o,.1*exp(-u),o) else c(o,exp(-u),o) }
for (l in list(c(300,350,350),c(500000,20,500000))) { cat("later sample", l, "\n"); m <- predict_model(rbind(c(300,350,350),c(.3,.05,.65),l), c("multinomial","dirichlet","multinomial"),1,3,NULL,numbers=n1); show(m,predict_table(m)) }
