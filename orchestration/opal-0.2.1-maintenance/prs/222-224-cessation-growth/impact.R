suppressMessages(devtools::load_all("/home/user/opal", quiet = TRUE))
cases <- list(
  opakapaka = { d <- opaka_quickstart_inputs()$data; d$A1 <- 1L; d },
  opal_baseline = opal_baseline_data,
  wcpo_bet = wcpo_bet_data)
for (m in names(cases)) for (off in c(0, -1)) {
  d <- cases[[m]]
  d$growth_model <- "cessation"; d$growth_sd_model <- "sd"; d$growth_age_offset <- off
  p <- get_parameters(d, model = m)
  old <- c(exp(p$log_CV1 + p$log_L1), exp(p$log_CV2 + p$log_L2))
  new <- exp(c(p$log_SD1, p$log_SD2))
  mu <- get_growth(d$n_age, d$A1, d$A2, growth_model = "cessation", L0 = exp(p$log_L0),
                   log_rmax = p$log_rmax, log_k_gc = p$log_k_gc, t50 = p$t50_gc, age_offset = off)
  cat(sprintf("%-14s off=%2d A1=%d A2=%d | L1=%.2f L2=%.2f | mu[A1]=%.2f mu[A2]=%.2f | SD1 %.3f -> %.3f (%+.1f%%) SD2 %.3f -> %.3f (%+.1f%%)\n",
      m, off, d$A1, d$A2, exp(p$log_L1), exp(p$log_L2), mu[d$A1], mu[d$A2],
      old[1], new[1], 100*(new[1]/old[1]-1), old[2], new[2], 100*(new[2]/old[2]-1)))
}
