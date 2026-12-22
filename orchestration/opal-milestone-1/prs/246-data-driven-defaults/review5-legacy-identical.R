# Review 5 (#246): under preset = "legacy", what #242 guarantees is unchanged.
# Run once per library (dev and the branch), then compare the two RDS files.
# Usage: Rscript --no-init-file review5-legacy-identical.R <lib> <out.rds>
args <- commandArgs(TRUE)
library(opal, lib.loc = args[1])
quiet <- function(e) suppressMessages(suppressWarnings(e))
quick <- opaka_quickstart_inputs()
wcpo <- get_data("wcpo_bet", include_parameters = TRUE)
src <- list(
  opal_baseline = list(data = opal_baseline_data, parameters = opal_baseline_parameters,
                       map = opal_baseline_map, calendar = list(first_year = 1952, dt = 0.25)),
  opakapaka = list(data = quick$data, parameters = quick$parameters, map = quick$map,
                   calendar = list(first_year = 1949, dt = 1)),
  wcpo_bet = list(data = wcpo$data, parameters = wcpo$parameters,
                  map = get_map(wcpo$parameters), calendar = list(first_year = 1952, dt = 0.25)),
  io_yft = list(data = io_yft_data, parameters = io_yft_parameters, map = io_yft_map,
                calendar = list(first_year = 1, dt = 0.25)))
ad <- getFromNamespace(".opal_adapter", "opal")
out <- list()
for (m in names(src)) {
  s <- src[[m]]
  cfg <- quiet(opal_from_legacy(s$data, s$calendar, s$parameters, s$map))
  a <- quiet(ad(cfg))
  out[[m]] <- list(
    cfg = cfg, adapter = a,
    roundtrip_data = identical(a$data[names(s$data)], s$data),
    roundtrip_par = identical(a$parameters, s$parameters),
    config_identity = identical(quiet(opal_config(cfg)), cfg),
    # weights() under the legacy preset: Dirichlet-multinomial on lengths.
    w = tryCatch(quiet(weights(cfg, "length_composition",
                               distribution = "dirichlet_multinomial"))$parameters,
                 error = function(e) conditionMessage(e)))
}
saveRDS(out, args[2])
cat("done\n")
