# opal's new engine with the switches of model.R. Changes the loaded namespace, for this study only.
ns <- asNamespace("opal"); original <- get(".opal_engine_curves", ns)
put <- function(name, value) { unlockBinding(name, ns); assign(name, value, envir = ns); lockBinding(name, ns) }
# Biology 1 is of the start of the year, biology 2 of its middle: growth half a year on.
put(".opal_engine_curves", function(parameters, inputs, with_maturity = FALSE) {
  if (is.null(inputs$study_mid)) return(original(parameters, inputs, with_maturity))
  one <- inputs; one$events$biology[!is.na(one$events$biology)] <- 1L; two <- one
  two$options$first_growth_age <- two$options$first_growth_age + 0.5
  a <- original(parameters, one, with_maturity); b <- original(parameters, two, with_maturity)
  b$biology[[1]]$natural_mortality <- a$biology[[1]]$natural_mortality
  for (n in c("biology", "selectivity", "selected_weight")) a[[n]] <- c(a[[n]][1], b[[n]][1])
  a
})
put(".opal_engine_check", function(inputs) invisible())
# `pulses`: removals at (k - 1/2) / pulses of the year, 0 for one at its start. `sizes`: of the
# removals, "start" or "middle". `index`: when the commercial index sees the stock, 0 or 0.5.
switch_inputs <- function(inputs, pulses = 0, sizes = "start", index = 0, within = "average") {
  inputs$options$length_within_age <- within; inputs$study_mid <- TRUE
  e <- inputs$events; r <- inputs$removals; x <- inputs$index_records; comm <- which(x$index == "index_1")
  new_e <- new_r <- list(); id <- 0L; x$event_new <- NA_integer_; acc <- inputs$accumulators; settle <- inputs$settlement; settle$new <- NA_integer_
  add <- function(row, fraction, end = NA, biology = row$biology) { id <<- id + 1L; row$event <- id; row$fraction <- fraction; row$fraction_end <- end; row$biology <- biology; new_e[[id]] <<- row; id }
  for (st in unique(e$step)) {
    z <- e[e$step == st, ]; rem <- z[z$kind == "removal", ]; surv <- z[z$kind == "survival", ]
    if (!nrow(surv)) { for (i in seq_len(nrow(z))) { k <- add(z[i, ], z$fraction[i], z$fraction_end[i]); if (z$kind[i] == "settlement") settle$new[settle$event == z$event[i]] <- k }; next }
    ix <- z[z$kind == "index", ]; late <- ix$ref %in% comm & index > 0; for (i in which(!late)) x$event_new[ix$ref[i]] <- add(ix[i, ], 0)
    sn <- z[z$kind == "snapshot", ]; for (i in seq_len(nrow(sn))) { k <- add(sn[i, ], 0, biology = 1L); acc$open[acc$accumulator == sn$ref[i]] <- k; acc$close[acc$accumulator == sn$ref[i]] <- k }
    at <- if (pulses == 0) 0 else (seq_len(pulses) - .5) / pulses; todo <- rbind(data.frame(at = at, what = 2), if (any(late)) data.frame(at = index, what = 1)); todo <- todo[order(todo$at, todo$what), ]; last <- 0
    for (i in seq_len(nrow(todo))) {
      if (todo$at[i] > last) { add(surv, last, todo$at[i]); last <- todo$at[i] }
      if (todo$what[i] == 1) for (j in which(late)) x$event_new[ix$ref[j]] <- add(ix[j, ], todo$at[i], biology = 2L) else if (nrow(rem)) {
        k <- add(rem, todo$at[i], biology = if (sizes == "middle") 2L else 1L); q <- r[r$event == rem$event, ]; q$event <- k; q$catch <- q$catch / length(at); new_r[[length(new_r) + 1]] <- q }
    }
    add(surv, last, 1)
    rest <- z[!z$kind %in% c("index", "removal", "survival", "snapshot"), ]; for (i in seq_len(nrow(rest))) { k <- add(rest[i, ], rest$fraction[i], rest$fraction_end[i]); if (rest$kind[i] == "settlement") settle$new[settle$event == rest$event[i]] <- k }
  }
  settle$event <- settle$new; settle$new <- NULL; inputs$settlement <- settle
  inputs$events <- do.call(rbind, new_e); inputs$removals <- do.call(rbind, new_r); x$event <- x$event_new; x$event_new <- NULL; inputs$index_records <- x
  for (i in seq_len(nrow(acc))) { k <- inputs$removals$event[which(inputs$removals$accumulator == acc$accumulator[i])]; if (length(k)) { acc$open[i] <- min(k); acc$close[i] <- max(k) } }
  inputs$accumulators <- acc; inputs
}
fit_inputs <- function(x, inputs, start = x$parameters, map = x$map, steps = 4) {
  o <- RTMB::MakeADFun(function(p) .opal_engine_objective(p, inputs), start, map = map, silent = TRUE); environment(o$env$f); b <- get_bounds(o, start)
  ctl <- list(eval.max = 1e4, iter.max = 1e4); r <- nlminb(o$par, o$fn, o$gr, lower = b$lower, upper = b$upper, control = ctl); r <- nlminb(r$par, o$fn, o$gr, lower = b$lower, upper = b$upper, control = c(ctl, list(rel.tol = 1e-13)))
  p <- r$par; for (k in seq_len(steps)) { g <- as.numeric(o$gr(p)); if (max(abs(g)) < 1e-8) break; q <- p - solve(o$he(p), g); if (is.finite(o$fn(q)) && o$fn(q) <= o$fn(p) + 1e-9) p <- q else break }
  pl <- o$env$parList(p); w <- ns$.opal_engine(pl, inputs, keep_history = TRUE); list(par = p, objective = o$fn(p), gradient = max(abs(o$gr(p))), B0 = exp(pl$log_B0), ssb = as.numeric(w$spawning_output)[1:75], parameters = pl, walk = w, obj = o)
}
environment(fit_inputs) <- list2env(list(ns = ns, switch_inputs = switch_inputs), parent = ns)

# The example's inputs on length bins of 1 cm from 0 to 95 (the compositions stay on their 5 cm).
fine_inputs <- function(i) {
  d <- i$data; d <- d[!grepl("^lf_", names(d))]; d$len_bin_start <- 0; d$len_bin_width <- 1; d$n_len <- 95L; d$len_lower <- 0:94; d$len_upper <- 1:95; d$len_mid <- 0:94 + .5
  d$maturity <- 1 / (1 + exp(-2.26 * (d$len_mid - 40.7))); d$fecundity <- 1.75e-5 * d$len_mid^2.99
  w <- as.data.frame(tidyr::pivot_wider(opaka_lf, id_cols = c("fishery", "year", "month", "ts"), names_from = "bin", values_from = "value", values_fill = 0)); w <- w[order(w$fishery, w$ts), ]
  d <- prep_lf_data(d, w, lf_keep_fisheries = c(1, 3), lf_var_adjust = rep(1, d$n_fishery), lf_addtocomp = 1e-10, lf_upper_edge = 90); d$lf_switch <- 1L
  i$parameters$par_sel <- convert_ss3_selex_to_rtmb(as.matrix(opaka_parameters$par_sel), c("logistic", "logistic", "double_normal"), d$len_mid); d$priors <- get_priors(i$parameters, d); i$data <- d; i
}
