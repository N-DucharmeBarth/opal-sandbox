# Effect of bug 1 today: at each stored optimum (bundled and sandbox case-study fits) evaluate the joint objective (all
# deviations as given) with the installed opal (OPAL_LIB) and report the largest harvest rate, the largest season total
# F (sum over fisheries; the posfun argument is 1 - sum_F), negative numbers and the posfun penalty.
# Run once per library (lib-dev = current dev, lib-fix = the fix) and compare with 05-compare-effect.R.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
SBR <- SB
read_obj <- function(f) { x <- readRDS(file.path(SBR, f)); if (!is.null(x$object)) list(fit = x$object) else x }
fits <- list()
add <- function(label, o) fits[[label]] <<- o
# bundled data
i <- opaka_quickstart_inputs(); add("opaka quickstart (start)", list(data = i$data, parameters = i$parameters, map = i$map, stored = NA))
q <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal")); add("opaka quickstart fit", q)
for (n in c("io_yft_c2_fit", "io_yft_age_sf_fit")) {
  f <- system.file("extdata", paste0(n, ".rds"), package = "opal"); if (nzchar(f)) add(n, tryCatch(opal_read(f), error = function(e) NULL)) }
add("opal_baseline (WCPO bet, start)", list(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map, stored = NA))
add("io_yft_data C2 (start)", list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map, stored = NA))
# case studies
cs <- list(`epo-bet` = "case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds", `npo-swo` = "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds",
           `npo-swo sexavg` = "case-studies/npo-swo/vignettes/data/npo-swo-opal-fits-sexavg.rds", `npo-bsh` = "case-studies/npo-bsh/vignettes/data/npo-bsh-opal-fits.rds",
           `swpo-alb` = "case-studies/swpo-alb/vignettes/data/swpo-alb-opal-fits.rds")
for (k in names(cs)) { l <- readRDS(file.path(SBR, cs[[k]])); for (n in names(l)) if (inherits(l[[n]], "opal_obj")) add(paste(k, n), l[[n]]) }
add("io-yft workflow fit (C2)", readRDS(file.path(SBR, "case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds"))$object)
add("io-yft export C2 fit", readRDS(file.path(SBR, "case-studies/io-yft/opal-export/inst/extdata/io_yft_c2_fit.rds"))$object)
rows <- list()
for (lab in names(fits)) {
  o <- fits[[lab]]; if (is.null(o)) next
  d <- o$data; par <- if (!is.null(o$fit$parameters)) o$fit$parameters else o$parameters; map <- o$map
  stored <- tryCatch(o$fit$opt$objective, error = function(e) NA_real_); if (is.null(stored)) stored <- NA_real_
  res <- tryCatch({
    obj <- suppressWarnings(RTMB::MakeADFun(func = cmb(opal_model, d), parameters = par, map = map, random = NULL, silent = TRUE))
    v <- as.numeric(obj$fn(obj$par)); r <- obj$report(obj$par)
    # total F per year-season, as do_dynamics() computes it: sum over fisheries of catch / (selected numbers [x weight] + 1e-6)
    N <- r$number_ysa; sel <- r$sel_fya; wt <- r$weight_fya_mod; cat_ <- d$catch_obs_ysf; fy <- d$first_yr_catch - d$first_yr + 1L
    sumF <- 0
    for (y in fy:d$n_year) for (s in seq_len(d$n_season)) { tot <- 0
      for (f in seq_len(d$n_fishery)) if (cat_[y, s, f] > 0) {
        den <- if (d$catch_units_f[f] == 1) sum(N[y, s, ] * sel[f, y, ] * wt[f, y, ]) else sum(N[y, s, ] * sel[f, y, ])
        tot <- tot + cat_[y, s, f] / (den + 1e-6) }
      sumF <- max(sumF, tot) }
    data.frame(model = lab, stored_objective = stored, joint_objective = v, max_hrate = max(r$hrate_ysa), max_sumF = sumF,
               min_1_minus_sumF = 1 - sumF, n_neg_numbers = sum(r$number_ysa < 0), min_number = min(r$number_ysa), lp_penalty = as.numeric(r$lp_penalty),
               n_random = length(o$random))
  }, error = function(e) data.frame(model = lab, stored_objective = stored, joint_objective = NA, max_hrate = NA, max_sumF = NA, min_1_minus_sumF = NA, n_neg_numbers = NA,
               min_number = NA, lp_penalty = NA, n_random = NA, note = conditionMessage(e)))
  if (!"note" %in% names(res)) res$note <- ""
  rows[[lab]] <- res; cat(lab, ":", format(res$joint_objective, digits = 12), " max hrate", format(res$max_hrate, digits = 4), " neg", res$n_neg_numbers, res$note, "\n")
}
tab <- do.call(rbind, rows); rownames(tab) <- NULL
write.csv(tab, file.path(OUTD, paste0("04-effect-", basename(Sys.getenv("OPAL_LIB")), ".csv")), row.names = FALSE)
