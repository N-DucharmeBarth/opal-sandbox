# Opakapaka with random rdev_y: supports by the plug-in distribution, and what a call costs.
suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE)); library(testthat)
setwd("/home/user/opal-300/tests/testthat"); for (f in list.files(".","^helper",full.names=TRUE)) source(f)
e <- walk_both(walk_config("opakapaka"))$e; e$random <- "rdev_y"
d <- suppressWarnings(suppressMessages(.opal_residual_data(e$composition_records,e$comp_obs)))
e$composition_records <- d$records; e$comp_obs <- d$comp_obs
o <- .opal_engine_object(e,.opal_engine_objective,e$parameters,silent=TRUE); print(system.time(o$fn()))
# a rough fit, so that predictions are near the data
print(system.time(opt <- nlminb(o$par,o$fn,o$gr,control=list(iter.max=60,eval.max=90)))); print(opt$message); print(opt$objective)
p <- o$env$parList(par=o$env$last.par.best); saveRDS(list(e=e,d=d,p=p,opt=opt),"/tmp/opaka-support/opaka.rds")
