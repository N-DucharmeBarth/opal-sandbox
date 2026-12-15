# Review 5 (#246): the one dispersion rule, per preset and composition type,
# over every weights() path. Usage: Rscript --no-init-file review5-one-rule.R <lib>
library(opal, lib.loc = commandArgs(TRUE)[1])
q <- function(e) suppressMessages(suppressWarnings(e))
base <- q(opal_from_legacy(opal_baseline_data, list(first_year = 1952, dt = 0.25),
                           opal_baseline_parameters, opal_baseline_map))
mk <- function(preset) q(opal_config(base$data, dt = 0.25, preset = preset, first_year = 1952,
  last_year = 2018, length_bins = c(start = opal_baseline_data$len_bin_start,
  width = opal_baseline_data$len_bin_width, count = opal_baseline_data$n_len)))
show <- function(cfg, label) {
  p <- cfg$parameters; p <- p[p$quantity == "composition_dispersion", ]
  lk <- cfg$likelihood; lk <- lk[lk$component %in% c("length_composition", "weight_composition"), ]
  cat(sprintf("%-55s dist=%s | rows=%d est=%s prior=%s init=%s origin=%s\n", label,
      paste(unique(lk$distribution), collapse = "/"), nrow(p),
      paste(unique(p$estimate), collapse = "/"), paste(unique(p$prior), collapse = "/"),
      paste(unique(p$init), collapse = "/"), paste(unique(p$origin), collapse = "/")))
}
for (preset in c("default", "legacy")) {
  cfg <- mk(preset)
  show(cfg, sprintf("[%s] opal_config()", preset))
  for (comp in c("length_composition", "weight_composition")) {
    for (d in c("dirichlet", "dirichlet_multinomial")) {
      mn <- q(weights(cfg, comp, distribution = "multinomial"))
      show(q(weights(mn, comp, distribution = d)), sprintf("[%s] %s: multinomial -> %s", preset, comp, d))
    }
    d1 <- q(weights(q(weights(q(weights(cfg, comp, distribution = "multinomial")), comp,
                     distribution = "dirichlet")), comp, distribution = "dirichlet_multinomial"))
    show(d1, sprintf("[%s] %s: mn -> dir -> dm", preset, comp))
    par <- if (comp == "length_composition") "length_comp_theta" else "weight_comp_theta"
    ed <- q(parameter_values(q(weights(cfg, comp, distribution = "dirichlet_multinomial")), par,
                             init = 5, estimate = preset == "legacy"))
    show(q(weights(ed, comp, n_cap = 500, distribution = "dirichlet_multinomial")),
         sprintf("[%s] %s: edit (estimate %s) -> same dist", preset, comp, preset == "legacy"))
  }
}
