a <- commandArgs(TRUE); source(file.path(a[1], "gap/ss3.R")); source(file.path(a[1], "gap/model.R")); em <- read_em(file.path(a[1], "ss3/em"))
catch <- em$ts[1:75, c("dead1", "dead2")]; rec <- em$ts[2:76, "recruits"]; pot <- em$bio$matfec; ssb <- em$ts[, "ssb"]
cat("report: SSB from its numbers", max(abs(em$N %*% pot / ssb - 1)), "\n")
go <- function(offset, width, within, timing, tails = "accumulate") run(em$N[1, ], rec, catch, pot, fleet_curves(offset, width, within, tails), timing)
say <- function(name, r) { q <- r$ssb / ssb; cat(sprintf("%-62s mean %.4f  1968 %.3f 1990 %.3f 2008 %.3f 2023 %.3f  range %.3f-%.3f\n", name, mean(q[1:75]), q[20], q[42], q[60], q[75], min(q[1:75]), max(q[1:75]))) }
fc <- fleet_curves(.5, 1, "selected", "accumulate"); for (f in 1:2) cat("fleet", f, "selectivity at age, largest difference to Asel2", signif(max(abs(fc[[f]]$sel - em$sel[[f]])), 2), "mean selected weight, relative", signif(max(abs(fc[[f]]$w / em$body[[f]] - 1)[3:44]), 2), "\n")
r <- go(.5, 1, "selected", "continuous"); say("SS3: continuous, mid-year sizes, 1 cm, selected weight", r); cat("  largest relative difference of numbers at age", signif(max(abs(r$N[1:76, ] / em$N - 1)), 2), "of catch at ages 2 and older", signif(max(abs(r$catch[[1]][, 3:44] / em$catch[[1]][, 3:44] - 1)), 2), "\n")
say("  the same with 50 pulses", go(.5, 1, "selected", "pulses"))
cat("-- opal's set-up, then one change at a time\n"); say("opal today: start, start sizes, 5 cm, average", go(0, 5, "average", "start", "renormalise"))
say("  #417: selected", go(0, 5, "selected", "start", "renormalise")); say("  1 cm bins", go(0, 1, "average", "start")); say("  mid-year sizes", go(.5, 5, "average", "start", "renormalise")); say("  catch in the middle", go(0, 5, "average", "middle", "renormalise")); say("  continuous catch", go(0, 5, "average", "continuous", "renormalise"))
cat("-- cumulative, opal to SS3\n"); say("continuous", go(0, 5, "average", "continuous", "renormalise")); say("+ mid-year sizes", go(.5, 5, "average", "continuous", "renormalise")); say("+ selected", go(.5, 5, "selected", "continuous", "renormalise")); say("+ 1 cm bins", go(.5, 1, "selected", "continuous"))
cat("-- catch and sizes together\n"); say("middle, mid-year sizes, 5 cm, average", go(.5, 5, "average", "middle", "renormalise")); say("middle, mid-year sizes, 5 cm, selected", go(.5, 5, "selected", "middle", "renormalise"))
