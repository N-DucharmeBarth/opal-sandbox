d <- commandArgs(TRUE)[1]; suppressMessages(pkgload::load_all(d, quiet=TRUE))
source(file.path("/home/user/opal-300","tests/testthat/helper-engine-inputs.R"), local=environment())
dat <- engine_data(); cp <- as.data.frame(dat$compositions)
b <- sort(unique(cp$bin_lower)); print(b)
# fish in the first bin, none in the second: an empty first bin once truncated at min_size
cp$count[cp$bin_lower==b[1]] <- 5; cp$count[cp$bin_lower==b[2]] <- 0
tb <- lapply(unclass(dat)[c("fleets","catch","indices")], as.data.frame)
dat <- engine_quiet(do.call(opal_data, c(tb, list(compositions=cp))))
for (tails in c("accumulate","truncate")) {
 cfg <- engine_quiet(weights(engine_config(data=dat), "length_composition", distribution="dirichlet", add_to_comp=0, min_size=b[2], tails=tails))
 r <- tryCatch({ s <- engine_quiet(opal_setup(cfg)); m <- engine_quiet(opal_rtmb(opal_build(opal_obj(s)))); g<-m$gr(); sprintf("objective %.5f, gradient finite %s", m$fn(), all(is.finite(g)))}, error=function(e) paste(class(e)[1], substr(conditionMessage(e),1,170)))
 cat(basename(d), tails, ":", r, "\n")
}
