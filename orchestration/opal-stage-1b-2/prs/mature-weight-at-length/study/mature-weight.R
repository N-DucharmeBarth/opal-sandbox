# The product of mean maturity and mean weight at age against the mean of their product over the lengths of an age.
# Rscript mature-weight.R opaka|bigeye   (from the root of opal's branch tmp-ss3-benchmark-article)
library(opal); what <- commandArgs(TRUE)[1]; q <- function(x) suppressWarnings(suppressMessages(x))
object <- function(cfg) q(opal_build(opal_obj(opal_setup(cfg, engine = "event_walk"))))
look <- function(x, n) { r <- q(opal_report(x)); s <- r$spawning_output; u <- r$spawning_output_unfished; list(s = s[seq_len(n)], d = s[n] / u[n], R0 = NA) }
pair <- function(name, apart, product, n, start = NULL) {
  a <- object(apart); b <- object(product); if (!is.null(start)) { a <- start(a); b <- start(b) }
  walk <- function(x) opal:::.opal_engine(if (is.null(x$fit)) x$parameters else x$fit$parameters, x$engine_inputs)
  t0 <- Sys.time(); fa <- q(opal_fit(a, newton_steps = 5L)); cat(name, "fit", round(as.numeric(Sys.time() - t0, units = "secs")), "s\n")
  # B0 and everything else held at the estimates with the separate means.
  inp <- b$engine_inputs; p <- fa$fit$parameters; wa <- opal:::.opal_engine(p, fa$engine_inputs); wb <- opal:::.opal_engine(p, inp)
  ea <- wa$biology[[1]]$spawning_potential[, 1]; eb <- wb$biology[[1]]$spawning_potential[, 1]; mid <- which(ea > .02 * max(ea) & ea < .9 * max(ea))
  cat(name, "| per fish at the ages that mature: product/apart", round(range((eb / ea)[mid]), 3), "| old fish", round(tail(eb / ea, 1), 4), "| R0 at the same B0", round(wb$R0 / wa$R0, 4), "\n")
  sa <- wa$spawning_output[1:n]; sb <- wb$spawning_output[1:n]; cat(name, "| all held: spawning output", round(mean(sb / sa), 4), "range", round(range(sb / sa), 4), "last", round(sb[n] / sa[n], 4), "\n")
  fb <- q(opal_fit(b, start = fa$fit$opt$par, newton_steps = 5L)); w2 <- opal:::.opal_engine(fb$fit$parameters, inp); s2 <- w2$spawning_output[1:n]
  cat(name, "| refitted: B0", round(c(exp(p$log_B0), exp(fb$fit$parameters$log_B0))), "ratio", round(exp(fb$fit$parameters$log_B0 - p$log_B0), 4), "spawning output mean", round(mean(s2 / sa), 4), "last", round(s2[n] / sa[n], 4), "| last over unfished", round(c(sa[n] / exp(p$log_B0), s2[n] / exp(fb$fit$parameters$log_B0)), 4), "| objective", round(fb$fit$opt$objective - fa$fit$opt$objective, 3), "| passes", fa$validation$fit$passes, fb$validation$fit$passes, "\n")
}
if (what == "opaka") {
  code <- tempfile(); knitr::purl("vignettes/opal-ss3-benchmark.qmd", code, documentation = 1L, quiet = TRUE); l <- readLines(code); stored <- readRDS("inst/extdata/opaka_ss3_benchmark.rds"); ss3 <- stored$ss3
  end <- grep("label: calculate", l)[1] - 1; eval(parse(text = l[1:end]))
  for (w in c(1, 5)) pair(paste("Opakapaka", w, "cm"), q(to_fit(with_ss3_numbers(opaka_model(w, FALSE))$cfg)), q(to_fit(with_ss3_numbers(opaka_model(w, TRUE))$cfg)), 75)
} else {
  d <- opal_baseline_data; cat("fecundity at length over length^3, first and last:", signif((d$fecundity / d$len_mid^3)[c(1, 40, 95)], 3), "years", d$n_year, "\n"); e <- d; e$spawning_potential <- d$maturity * d$fecundity
  cfg <- function(d) q(opal_from_legacy(d, list(first_year = 1952, dt = 0.25), opal_baseline_parameters, opal_baseline_map)); pair("Bigeye 2 cm", cfg(d), cfg(e), d$n_year)
}
