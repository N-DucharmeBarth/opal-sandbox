# Claim 6: (a) code: posfun()'s capped value is discarded (printed lines); (b) objective at stored optima under opal 8ee5dd9
# and 8ee5dd9 + patch 0001 (run this script once per library: R_REVIEW_LIB=/home/user/rlib8ee or /home/user/rlibfix);
# (c) tape size. Compare the two outputs with s06b-compare.R.
source("00-common.R"); lib <- basename(.libPaths()[1])
SB <- "/home/user/opal-sandbox"; fits <- list()
fits[["opaka quickstart fit"]] <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal"))
fits[["opal_baseline (WCPO bet, start)"]] <- list(data = opal_baseline_data, parameters = opal_baseline_parameters, map = opal_baseline_map)
fits[["io_yft_data C2 (start)"]] <- list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map)
for (k in c("epo-bet", "npo-swo", "npo-bsh")) { l <- readRDS(file.path(SB, sprintf("case-studies/%s/vignettes/data/%s-opal-fits.rds", k, k)))
  for (n in names(l)) if (inherits(l[[n]], "opal_obj")) fits[[paste(k, n)]] <- l[[n]] }
fits[["io-yft run fit 1 (penalised)"]] <- readRDS(file.path(IO, "01-fit-fixed.rds"))$fit
rows <- list()
for (lab in names(fits)) { o <- fits[[lab]]; par <- o$fit$parameters %||% o$parameters
  r <- tryCatch({ obj <- suppressWarnings(RTMB::MakeADFun(func = cmb(opal_model, o$data), parameters = par, map = o$map, silent = TRUE))
    v <- obj$fn(obj$par); rp <- obj$report(obj$par)
    tape <- if (lab %in% c("opaka quickstart fit", "io_yft_data C2 (start)", "opal_baseline (WCPO bet, start)")) .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)$opstack_size else NA
    data.frame(model = lab, objective = sprintf("%.17g", v), max_hrate = max(rp$hrate_ysa), lp_penalty = rp$lp_penalty, neg = sum(rp$number_ysa < 0), tape_ops = tape) },
    error = function(e) data.frame(model = lab, objective = NA, max_hrate = NA, lp_penalty = NA, neg = NA, tape_ops = NA))
  rows[[lab]] <- r }
tab <- do.call(rbind, rows); rownames(tab) <- NULL; print(tab)
write.csv(tab, file.path(ROUT, sprintf("s06-%s.csv", lib)), row.names = FALSE)
