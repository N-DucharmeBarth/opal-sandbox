# D1 of the review: what changes when the CV of length at age is held below A1 and from A2 on, as
# Stock Synthesis does with CV_Growth_Pattern 0 and opal with the form "sd"?
# Arguments: an R library with opal (538fe5f5, or the same with the change below), "stored" or
# "patched" (the start: the estimates of the stored fit, or those of the changed model), and the
# stored fits, case-studies/npo-bsh/vignettes/data/npo-bsh-opal-fits.rds.
#
# The change, in opal_model() (R/model.R), for the form "cv":
#   lo <- as.numeric(seq_len(n_age) < A1); hi <- as.numeric(seq_len(n_age) >= A2)
#   cv_a <- CV1 + (mu_a - L_ref1) / (L_ref2 - L_ref1) * (CV2 - CV1)
#   sd_a <- mu_a * ((1 - lo - hi) * cv_a + lo * CV1 + hi * CV2)
a <- commandArgs(TRUE)
library(opal, lib.loc = a[1])
quiet <- function(x) suppressMessages(suppressWarnings(x))
x <- readRDS(a[3])$O2
kept <- "hold-cv-start.rds"
start <- if (a[2] == "stored") x$fit$parameters else readRDS(kept)
f <- quiet(opal_fit(quiet(opal_obj(x$data, start, map = x$map, random = x$random,
                                   bounds = x$bounds)), newton_steps = 3L, n_passes = 4L))
if (a[2] == "stored") saveRDS(f$fit$parameters, kept)
r <- opal_rtmb(f)$report(f$fit$opt$par)
last <- tail(r$spawning_biomass_y, 1)
print(c(objective = f$fit$opt$objective, B0 = r$B0, last = last, depletion = last / r$B0),
      digits = 8)
