# opal_msy() of both engines on IO yellowfin, with equal weights for the fleets that fish in every quarter.
# 0.2.0 takes the last quarter as its year, so its MSY is that of a quarter.
suppressMessages(devtools::load_all("/home/user/opalmsy", quiet = TRUE))
cfg <- setup_legacy_config("io_yft")
x <- s301_attach(cfg)
r <- x$engine_inputs$removals
last <- x$engine_inputs$steps$step[x$engine_inputs$steps$year == max(x$engine_inputs$steps$year)]
e <- x$engine_inputs$events$event[x$engine_inputs$events$step %in% last]
all4 <- names(which(table(r$fleet[r$event %in% e & r$catch > 0]) == 4))
fleets <- cfg$data$fleets$fleet
w <- stats::setNames(as.numeric(fleets %in% all4), fleets)
old <- s301_attach(s301_quiet(opal_obj(opal_setup(cfg, engine = "0.2.0"))))
o <- opal_derived(s301_quiet(opal_msy(old, unname(w))), "msy")$draws
# The same rate in every quarter: a period's pattern of the seasons would be kept, so it is made flat.
pass <- .opal_object_pass(x); pass$harvest_rate[] <- 0.01
n <- .opal_msy_one(x$fit$parameters, pass, .opal_object_inputs(x), last, last,
                   list(fleet = unique(r$fleet), weight = (unique(r$fleet) %in% all4) / length(all4)), 1, 201L)$row
print(rbind(old = c(o$msy, o$b_msy, o$u_msy), new = c(n$msy / 4, n$b_msy, n$u_msy)), digits = 10)
print(system.time(s301_quiet(opal_msy(x, period = c(max(cfg$calendar$year) - 4, max(cfg$calendar$year))))))
