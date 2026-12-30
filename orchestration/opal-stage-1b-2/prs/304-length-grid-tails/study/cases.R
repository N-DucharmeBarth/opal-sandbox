# The cases of the study: a model, or a model with its length grid cut at one end.
study_case <- function(case) {
  switch(case,
    # Ends at 70 cm, not 90; mean length of the oldest age 67 cm.
    opakapaka_ends_low = cut_grid(study_config("opakapaka"), top = 4L),
    # Starts at 30 cm, not 5; mean lengths of the first two ages 19 and 30 cm.
    opakapaka_starts_high = cut_grid(study_config("opakapaka"), bottom = 5L),
    # Ends at 150 cm, not 205; mean length of the oldest age 144 cm.
    io_yft_ends_low = cut_grid(study_config("io_yft"), top = 11L),
    # Starts at 35 cm, not 10; mean lengths of the first two ages 22 and 35 cm.
    io_yft_starts_high = cut_grid(study_config("io_yft"), bottom = 5L),
    # The legacy preset's rules, as the stored fit had them: with the default ones the fit fails its check.
    epo_bet_legacy = {
      x <- study_config("epo_bet")
      x$settings$value[x$settings$setting == "preset"] <- list("legacy")
      x
    },
    epo_bet_fixed = study_config("epo_bet"),
    study_config(case))
}

# `epo_bet_fixed`: 11 of the selectivity parameters run away to a zero-width limb or a zero end of the
# curve; the objective does not depend on them there, so the fit of `epo_bet` fails its check. They are
# held at the values they had reached (as npo-swo's stored fit O2b does), the rest is estimated.
hold_runaways <- function(s, case) {
  if (case != "epo_bet_fixed") return(s)
  codes <- c(4, 8, 12, 20, 22, 27, 31, 35, 36, 39, 48)
  reached <- readRDS("results/fits/epo_bet-renormalise.rds")$par
  reached <- unname(reached[names(reached) == "par_sel"])
  e <- s$engine_inputs
  code <- as.integer(e$map$par_sel)
  held <- code %in% codes
  e$parameters$par_sel[held] <- reached[code[held]]
  e$map$par_sel <- factor(replace(code, held, NA))
  s$engine_inputs <- e
  s
}
