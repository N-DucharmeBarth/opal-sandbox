suppressMessages(devtools::load_all(Sys.getenv("DD"),quiet=TRUE)); source("/home/user/opal/tests/testthat/helper-spec-379.R"); library(testthat)
ex<-parse("/home/user/opal/tests/testthat/test-silent-changes-baseline.R"); for(k in 1:3) eval(ex[[k]])
parameters<-opal_baseline_parameters; parameters$log_wf_tau<-NULL
r<-try({x<-printed(said(parameters),data=opal_baseline_data,parameters=parameters); expect_true(all(names(x$map)%in%names(parameters)))},silent=TRUE); cat(basename(Sys.getenv("DD")),if(inherits(r,"try-error")) paste("FAILS",r) else "passes","\n")
