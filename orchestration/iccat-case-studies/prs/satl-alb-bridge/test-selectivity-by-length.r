# Test, not used by the report: albacore model O3 with opal's use of selectivity by length changed in memory (opal itself is
# not changed). The curve by length is kept for the predicted lengths, the weight of the catch and indices in weight.
# Argument: "age" = also SS3's harvest limit by age, "sum" = opal's own limit on the sum of the fleets' rates
lim = commandArgs(TRUE)[1] == "age"        # SS3's harvest limit by age in place of opal's
# the configurations: script 04 up to its first evaluation
local({
    f = file.path(this.path::this.proj(), "case-studies", "satl-alb", "scripts", "04-convert-fit-satl-alb-opal.r")
    l = readLines(f); l = l[seq_len(grep("^# Evaluate at the starting values", l) - 2L)]
    eval(parse(text = sub("this.path::this.proj()", deparse(this.path::this.proj()), l, fixed = TRUE)), globalenv())
}); options(width = 170)
if (lim) limit_by_age()
ns = asNamespace("opal"); K = new.env()
lwt = 1.3718e-5; lwb = 3.0973
sel0 = ns$get_selectivity; dyn0 = ns$do_dynamics; cpue0 = ns$get_cpue_like
put = function(n, f) utils::assignInNamespace(n, f, "opal")
put("get_selectivity", function(data, par_sel, pla, len_mid, age_a = NULL) {
    "[<-" = RTMB::ADoverload("[<-")
    out = sel0(data, par_sel, pla, len_mid, age_a)
    K$key = list(); K$w = array(0, dim = dim(out)); w = K$w
    forms = suppressMessages(suppressWarnings(ns$.opal_option_names(data$sel_type_f, "sel_type_f", "get_selectivity", "sel_type_f", warn = FALSE)))
    for (f in seq_len(data$n_fishery)) {
        s = ns$sel_length(len_mid, par_sel[f, ], forms[f]); a = out[f, 1, ] + 1e-12
        key = pla * s                                  # length x age: P(l | a) s(l)
        for (i in seq_along(a)) key[, i] = key[, i] / a[i]          # lengths of the fish taken at age
        K$key[[f]] = key
        wa = c(t(key) %*% (lwt * len_mid^lwb))
        for (y in seq_len(data$n_year)) w[f, y, ] = wa
    }
    K$w = w
    out
})
g = dyn0; b = body(g); body(g) = as.call(c(as.name("{"), quote(weight_fya <- K$w), as.list(b)[-1])); environment(g) = local({K = K; environment()}, new.env(parent = environment(dyn0))); environment(g) = list2env(list(K = K), parent = environment(dyn0)); put("do_dynamics", g)
g = cpue0; body(g) = as.call(c(as.name("{"), quote(weight_fya <- K$w), as.list(body(g))[-1])); environment(g) = list2env(list(K = K), parent = environment(cpue0)); put("get_cpue_like", g)
g = ns$get_length_like; code = deparse(g); i = grep("pred_yl <- .opal_matmul(catch_ya, t(pla))", code, fixed = TRUE); stopifnot(length(i) == 1)
code[i] = "pred_yl <- .opal_matmul(catch_ya, t(K$key[[f]]))"; g = eval(parse(text = code), list2env(list(K = K), parent = ns)); put("get_length_like", g)

cfg = cfgs[["O3"]]; b0 = as.data.table(cfg$parameters)[parameter == "B0", init]
ob = suppressMessages(opal_build(opal_obj(opal_setup(parameter_values(cfg, "B0", init = 1e6, upper = 1e8)))))
obj = opal_rtmb(ob); p = obj$par; p[["log_B0"]] = log(b0); rp = obj$report(p)
ss = sapply(1956:2025, function(y) ss3_dq(ss3$length, paste0("SSB_", y)))
cat("AT SS3's ESTIMATES (step 06): SSB2024 opal", rp$spawning_biomass_y[69], "SS3", ss[69], "| max difference in SSB", max(abs(rp$spawning_biomass_y / ss - 1)), "\n")
lb = as.data.table(ss3$length$likelihoods_by_fleet); d = ob$data; obs = matrix(d$lf_obs_flat, nrow = 30)
sat = apply(obs, 2, function(n) lgamma(sum(n) + 1) - sum(lgamma(n + 1)) + sum(ifelse(n > 0, n * log(n / sum(n)), 0)))
print(rbind(ss3 = unlist(lb[Label == "Length_like", 3:7]), opal = as.numeric(tapply(rp$lp_lf + sat, d$lf_fishery, sum))))
fits = lapply(c(1, 1.15, 1.4), function(k) tryCatch({
    x = p; x[["log_B0"]] = log(b0 * k)
    q = suppressMessages(suppressWarnings(opal_fit(ob, start = x, newton_steps = 3, control = list(eval.max = 5000, iter.max = 5000))))
    o = opal_rtmb(q); z = o$report(q$fit$opt$par)
    data.table(start = k, nll = q$fit$opt$objective, gradient = max(abs(o$gr(q$fit$opt$par))), b0 = z$B0, ssb2024 = z$spawning_biomass_y[69], length = sum(z$lp_lf_w), survey = sum(z$lp_cpue_w), penalty = sum(z$lp_penalty), max_age = max(apply(z$hrate_ysfa[, 1, , ], c(1, 3), sum)))
}, error = function(e) data.table(start = k, err = substr(conditionMessage(e), 1, 90))))
print(rbindlist(fits, fill = TRUE)); cat("SS3 step 06: SSB0", ss3_dq(ss3$length, "SSB_Virgin"), "SSB2024", ss[69], "\n")
