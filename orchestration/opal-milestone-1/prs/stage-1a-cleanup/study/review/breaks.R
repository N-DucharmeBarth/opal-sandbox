b <- function(file, fun, old, new, n = 1L) list(file = file, fun = fun, old = old, new = new, n = n)
E_ <- "opal-estimates.R"; S_ <- "opal-setup.R"; C_ <- "composition-schemes.R"; O_ <- "opal-object.R"; L_ <- "opal-legacy.R"
adj <- 'if (!is.na(adjust) && adjust > 0) n <- n / adjust'
med <- 'if (stats::median(n) > .opal'
breaks <- list(
 s1 = list(b(E_, ".opal_sel_fit_context", "(min_age + seq_len(data$n_age) - 1) * s$dt", "(min_age + seq_len(data$n_age)) * s$dt")),
 s2 = list(b("plot-meta.R", ".opal_plot_tables", "else as.character(sel_versions)", "else rev(as.character(sel_versions))")),
 s3 = list(b(E_, ".opal_estimates_check", "if (!isTRUE(all.equal(as.numeric(fit_ages), as.numeric(cfg_ages)))) {", "if (FALSE) {")),
 s4 = list(b(E_, ".opal_estimates_check", "fail(if (is.null(s$dt)) {", "fail(if (TRUE) {")),
 s5 = list(b("plot-meta.R", ".opal_plot_tables", 'sel_versions = if (is.null(sel_versions)) NULL else as.character(sel_versions)', 'sel_versions = NULL')),
 s6 = list(b(E_, ".opal_sel_label_bounds", "is.na(i) || e$label[i] == e$engine_name[i]", "is.na(i)")),
 s7 = list(b(E_, ".opal_sel_fit_context", '* s$dt, "yr", s$dt)', '* s$dt, "cm", s$dt)')),
 s8 = list(b("opal-lifecycle.R", ".opal_attach_fit", "\n  x <- opal_build(x)\n", "\n  if (is.null(x$runtime)) stop('unbuilt')\n")),
 m1 = list(b(S_, ".opal_setup_message_composition_n", med, "if (min(n) > .opal")),
 m2 = list(b(S_, ".opal_setup_message_composition_n", med, "if (max(n) > .opal")),
 m3 = list(b(S_, ".opal_setup_message_composition_n", adj, "if (!is.na(adjust) && adjust > 0) n <- n * adjust")),
 m4 = list(b(S_, ".opal_setup_message_composition_n", "pmin(n, cap)", "pmax(n, cap)")),
 m5 = list(b(S_, ".opal_setup_composition_steps", "rowsum(d$count, id", "rowsum(d$count * 0 + 1, id")),
 m6 = list(b(S_, ".opal_setup_message_composition_n", med, "if (sum(n) > .opal")),
 m7 = list(b(S_, ".opal_setup_message_composition_n", med, "if (stats::median(n) > 5 * .opal")),
 g1 = list(b(L_, ".opal_prepare_quietly", "on.exit(options(old))", 'on.exit(options(old["opal.setup_fleets"]))')),
 g2 = list(b(L_, ".opal_adapter_compositions", ".opal_prepare_quietly(prep_wf_data, args, named)", "{options(opal.dm_report_fisheries = integer(0)); do.call(prep_wf_data, args)}")),
 g3 = list(b(L_, ".opal_adapter_compositions", ".opal_prepare_quietly(prep_lf_data, args, named)", "{options(opal.dm_report_fisheries = integer(0)); do.call(prep_lf_data, args)}")),
 i1 = list(b(O_, ".opal_start_findings", "order(over[, 1], over[, 2])", "order(-over[, 1], over[, 2])")),
 i2 = list(b(O_, ".opal_start_findings", "(over[1] - 1L) * n_season + over[2]", "(over[1] - 1L) * n_season + over[2] + 1L")),
 i3 = list(b(O_, ".opal_start_findings", "total > 1, arr.ind", "total > 2, arr.ind")),
 i4 = list(b(O_, ".opal_start_findings", 'any(!is.finite(weighted(n)))', 'all(!is.finite(weighted(n)))')),
 i5 = list(b(O_, ".opal_start_findings", "if (is.nan(b0) || !is.na(b0)) {", "if (FALSE) {")),
 i6 = list(b(O_, ".opal_start_findings", "sum)\n", "max)\n")),
 t1 = list(b(C_, ".opal_truncate_warning_stored", "function(i) p[i, ]", "function(i) p[nrow(p) + 1L - i, ]")),
 t2 = list(b(L_, ".opal_adapter", 'ifelse(ctx$fleets %in% off, NA, ctx$fleets)', 'ctx$fleets'), b(C_, ".opal_truncate_warning", "!(removed %in% 1)", "TRUE")),
 t3 = list(b(C_, ".opal_truncate_warning_stored", 'counts <- Map(`*`, p, field("n"))', 'counts <- Map(`*`, p, field("n")); counts[duplicated(field("fishery"))] <- lapply(counts[duplicated(field("fishery"))], `*`, 0)')),
 t4 = list(b(L_, ".opal_legacy_likelihood", "r$tails <- rep(tails, nrow(r))", 'r$tails <- rep("accumulate", nrow(r))')),
 t5 = list(b(C_, ".opal_truncate_warning_stored", 'Map(`*`, p, field("n"))', 'Map(`*`, p, sqrt(field("n")))')),
 t6 = list(b(C_, ".opal_truncate_warning_stored", 'split(seq_along(p), field("fishery"))) <-', 'rev(split(seq_along(p), field("fishery")))) <-', 0L)),
 t7 = list(b(C_, ".opal_truncate_warning", "bin < lo", "bin <= lo")),
 t8 = list(b(C_, ".opal_truncate_warning", "sum(fish[1:2, of]) / sum(fish[3L, of])", "mean(colSums(fish[1:2, of, drop = FALSE]) / fish[3L, of])")),
 t9 = list(b(L_, ".opal_prepare_quietly", "opal.setup_fleets = fleets", "opal.setup_fleets = rev(fleets)")),
 none = list())
breaks$t6 <- NULL
breaks$c1 <- list(b("opal-lifecycle.R", ".opal_attach_fit", '.opal_abort("fit_attach_failed", paste0(', '(function(i, t) stop(t, call. = FALSE))("x", paste0('))
breaks$c2 <- list(b("opal-lifecycle.R", ".opal_at_bounds_warning", '.opal_condition("converged_at_bounds", text, "warning")', 'warningCondition(text, class = "opal_converged_at_bounds", call = NULL)'),
                  b("opal-lifecycle.R", ".opal_at_bounds_warning", '.opal_condition("posterior_at_bounds", text, "warning")', 'warningCondition(text, class = "opal_posterior_at_bounds", call = NULL)'))
breaks$c2[[2]]$old <- 'if (identical(context, "fit")) {\n    .opal_condition("converged_at_bounds", text, "warning")\n  } else {\n    .opal_condition("posterior_at_bounds", text, "warning")\n  }'
breaks$c2[[2]]$new <- 'warningCondition(text, class = if (identical(context, "fit")) "opal_converged_at_bounds" else "opal_posterior_at_bounds", call = NULL)'
breaks$c2 <- breaks$c2[2]
breaks$s8 <- list(b("opal-lifecycle.R", ".opal_attach_fit", "\n  x <- opal_build(x)\n", "\n  if (is.null(x$build)) stop('unbuilt')\n", 2L))
late <- 'counts <- Map(`*`, p, field("n")); late <- stats::ave(seq_along(p), field("fishery"), FUN = seq_along) > 5; counts[late] <- lapply(counts[late], `*`, 0)'
breaks$t10 <- list(b(C_, ".opal_truncate_warning_stored", 'counts <- Map(`*`, p, field("n"))', late))
breaks$n1 <- list(b(L_, ".opal_prepare_quietly", "on.exit(options(old))", 'on.exit(options(old["opal.dm_report_fisheries"]))'))
breaks$n2 <- list(b(L_, ".opal_prepare_quietly", "on.exit(options(old))", "on.exit(options(Filter(Negate(is.null), old)))"))
breaks$n3 <- list(b(O_, ".opal_start_findings", "NA_real_ else max(v))", "NA_real_ else mean(v))"))
breaks$n4 <- list(b(O_, ".opal_start_findings", "total <- apply(per_fleet, 1:2, sum)", "total <- apply(per_fleet[, , 1:8, drop = FALSE], 1:2, sum)"))
breaks$n5 <- list(b(O_, ".opal_start_findings", "(over[1] - 1L) * n_season + over[2]", "over[1] + (over[2] - 1L) * dim(hrate)[1]"))
