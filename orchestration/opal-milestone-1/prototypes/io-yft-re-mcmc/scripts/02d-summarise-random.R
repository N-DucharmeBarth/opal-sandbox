source("/home/user/work/s/00-setup.R"); source("/home/user/work/s/common.R")
w <- readRDS(file.path(OUT, "02b-re-warm.rds")); s <- readRDS(file.path(OUT, "02b-re-warm-sd.rds")); sd <- s$sd
fx <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
obj$fn(w$opt$par); par <- obj$env$last.par.best
fit <- fx   # data/weights identical
rep <- obj$report(par); pls <- obj$env$parList(par = par)
d <- fx$data; fw <- fleet_weights(fx)
pt <- c(B0 = rep$B0, R0 = rep$R0, sigma_r = rep$sigma_r, depl_term = tail(rep$static_depletion_y, 1), dyn_depl_term = tail(rep$dynamic_depletion_y, 1),
  SB_term = tail(rep$spawning_biomass_y, 1), setNames(pls$rdev_y[rdev_idx], paste0("rdev_", rdev_idx)), rdev_mean = mean(pls$rdev_y), rdev_sd = sd(pls$rdev_y))
ms <- msy_at(fx, obj, par, fw)
fe <- summary(sd, "fixed"); nm <- rownames(fe); rr <- summary(sd, "report"); rs <- rr[grep("^static_depletion_y", rownames(rr)), , drop = FALSE]
rand_se <- sd$diag.cov.random^0.5
res <- list(sec_fit_warm = w$sec, nf = w$nf, ng = w$ng, iterations = w$opt$iterations, objective_marginal = w$opt$objective, conv = w$opt$message,
  point = pt, msy = ms, depl_se = tail(rs[, 2], 1), log_B0_se = fe[nm == "log_B0", 2], log_sigma_r_est = fe[nm == "log_sigma_r", ], rdev_se = rand_se[rdev_idx],
  max_gr_outer = max(abs(sd$gradient.fixed)), pdHess = sd$pdHess, fw = fw, rdev = pls$rdev_y, rdev_se_all = rand_se)
saveRDS(res, file.path(OUT, "02-summary-random.rds")); str(res, 1); print(pt); print(ms)
