# Test, not used by the report: albacore fits with the parameters on bounds or without curvature fixed in opal's configuration,
# so that opal gives its own standard errors. Run from the root of the repository. Arguments: o1, o3 or o4; a second argument
# also moves each fixed parameter by e or 1/e (on the logit scale for fractions) and refits
.libPaths(c("/opt/opal-0.2.9001", .libPaths())); suppressMessages({library(opal); library(data.table)}); options(opal.quiet = TRUE, width = 180)
j = commandArgs(TRUE)[1]
f = readRDS(sprintf("case-studies/satl-alb/model-files/opal/satl-alb-%s-fit.rds", j))
f0 = f; j0 = j; # the configurations: script 04 up to its first evaluation
local({
    f = file.path(this.path::this.proj(), "case-studies", "satl-alb", "scripts", "04-convert-fit-satl-alb-opal.r")
    l = readLines(f); l = l[seq_len(grep("^# Evaluate at the starting values", l) - 2L)]
    eval(parse(text = sub("this.path::this.proj()", deparse(this.path::this.proj()), l, fixed = TRUE)), globalenv())
}); f = f0; j = j0; cfg = cfgs[[sub("^o", "O", j)]]; options(width = 180)
stopifnot(inherits(cfg, "opal_config"))
e = as.data.table(suppressMessages(opal_estimates(f$fit, sdreport = FALSE)))
held = e[engine_name %in% f$par[held == TRUE, parameter]]
free = f$par[held == FALSE]
setf = function(cfg, h, value = h$estimate) { for (i in seq_len(nrow(h))) cfg = parameter_values(cfg, "selectivity", version = h$version[i], index = h$index[i], init = value[i], estimate = FALSE); cfg }
t0 = Sys.time()
run = function(cfg, start) {
  ob = opal_build(opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1e6, upper = 1e8))))
  names(start) = names(opal_rtmb(ob)$par)
  suppressMessages(suppressWarnings(opal_fit(ob, start = start, newton_steps = 3, control = list(eval.max = 5000, iter.max = 5000))))
}
cfg1 = setf(cfg, held)
r = run(cfg1, free$estimate)
o = opal_rtmb(r); p = r$fit$opt$par; rp = o$report(p)
es = withCallingHandlers(as.data.table(opal_estimates(r)), message = function(m) cat("OPAL SAYS:", conditionMessage(m)))
cat(j, "fixed", nrow(held), "| nll", f$nll, "->", r$fit$opt$objective, "| gradient", max(abs(o$gr(p))), "| missing SE", sum(is.na(es$se)), "of", nrow(es), "\n")
s = summary(RTMB::sdreport(o, par.fixed = p)); sb = s[rownames(s) == "spawning_biomass_y", ]
n = nrow(sb); k = 69
cat("SSB2024", sb[k, 1], "SE", sb[k, 2], "| report", f$ssb_se[69], "| B0", es[parameter == "B0", estimate], "SE", es[parameter == "B0", se], "| report", f$report$B0 * f$par[parameter == "log_B0", se], "\n")
m = merge(es[, .(engine = paste(parameter, version, index), se)], e[, .(engine = paste(parameter, version, index), engine_name)], by = "engine")
s2 = summary(RTMB::sdreport(o, par.fixed = p, hessian.fixed = o$he(p))); cat("SSB2024 SE with the exact Hessian", s2[rownames(s2) == "spawning_biomass_y", 2][k], "| B0", rp$B0 * s2[1, 2], "\n")
print(Sys.time() - t0)
# sensitivity: each fixed parameter moved on opal's internal scale, in its bounds
g = f$fit$bounds; pn = f$par
if (length(commandArgs(TRUE)) > 1) {
  tr = function(h, x, d) { # scale: fractions logit, others log
    if (grepl("fraction|^end$|^start$", h$slot)) plogis(qlogis(x) + d) else x * exp(d) }
  out = rbindlist(lapply(seq_len(nrow(held)), function(i) rbindlist(lapply(c(-1, -0.4, 0.4, 1), function(d) {
    h = held[i]; v = tr(h, h$estimate, d); v0 = held$estimate; v0[i] = v
    x = tryCatch({q = run(setf(cfg, held, v0), p); z = opal_rtmb(q)$report(q$fit$opt$par); data.table(dnll = q$fit$opt$objective - r$fit$opt$objective, dssb = z$spawning_biomass_y[69] - sb[k, 1])}, error = function(err) data.table(dnll = NA_real_, dssb = NA_real_))
    data.table(label = h$label, bound = h$at_bound, d, value = v, x)
  }))))
  out[, in_se := dssb / sb[k, 2]]; print(out, digits = 3, nrows = 200); print(Sys.time() - t0)
}
