# Seasonal check: the bundled models are all one season per year, so this
# makes a two-season Opakapaka variant (each year's catch split 40/60 across
# seasons, fleet 3's catch in season 2 only, index 1 in season 1 and index 2
# in season 2) and compares p1_model with opal_model as equality.R does.
# Usage: Rscript --no-init-file equality-seasonal.R <out.csv>
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "engine-loop.R"))
inp <- p1_inputs("opaka")
d <- inp$data
c1 <- d$catch_obs_ysf
c2 <- array(0, c(d$n_year, 2L, d$n_fishery))
c2[, 1, ] <- 0.4 * c1[, 1, ]; c2[, 2, ] <- 0.6 * c1[, 1, ]
c2[, 1, 3] <- 0; c2[, 2, 3] <- c1[, 1, 3]
d$catch_obs_ysf <- c2; d$n_season <- 2L
d$cpue_data$ts <- (d$cpue_data$ts - 1) * 2 + ifelse(d$cpue_data$index == 1, 1, 2)
inp$data <- d
objs <- list(opal = p1_obj(inp, "opal"), p1_batched = p1_obj(inp, "p1_batched"),
             p1_event = p1_obj(inp, "p1_event"))
x0 <- objs$opal$par; set.seed(1)
pts <- list(start = x0, perturbed = x0 + rnorm(length(x0), 0, 0.02))
rows <- list()
for (pn in names(pts)) {
  x <- pts[[pn]]; f0 <- objs$opal$fn(x); g0 <- as.vector(objs$opal$gr(x))
  for (en in c("p1_batched", "p1_event")) {
    f1 <- objs[[en]]$fn(x); g1 <- as.vector(objs[[en]]$gr(x))
    rel <- abs(g1 - g0) / pmax(abs(g0), 1e-300)
    rows[[length(rows) + 1]] <- data.frame(model = "opaka_2season", point = pn, engine = en,
      n_par = length(x), nll_opal = f0, nll_p1 = f1, nll_abs_diff = abs(f1 - f0),
      nll_rel_diff = abs(f1 - f0) / abs(f0), gr_max_abs_diff = max(abs(g1 - g0)),
      gr_max_rel_diff = max(rel[abs(g0) > 0]), gr_max_abs = max(abs(g0)),
      gr_n_differ = sum(g1 != g0), finite = is.finite(f1) && all(is.finite(g1)))
  }
}
res <- do.call(rbind, rows); print(res, digits = 4)
suppressWarnings(write.table(res, args[1], sep = ",", row.names = FALSE,
  col.names = !file.exists(args[1]), append = TRUE))
