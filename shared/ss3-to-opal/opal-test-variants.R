# Two tests of opal 0.2.9001 for the ICCAT case studies. They replace functions of the loaded package in memory, in the
# process that calls them; opal's files are not changed. Call them in a forked process (parallel::mclapply()), before
# opal_build().

# SS3's harvest limit in place of opal's
#   opal: posfun() penalty when the SUM OVER FLEETS of the full harvest rates F_f = catch_f / vulnerable biomass_f exceeds 1
#   here: the same penalty when the share taken of an AGE, sum_f F_f s_fa, exceeds 0.95 (SS3's limit with Pope's equation)
# Only the penalty differs. As in opal, rates above the limit are not capped in the dynamics
opal_limit_by_age = function() {
    f = getFromNamespace("do_dynamics", "opal")
    code = deparse(f)
    i = grep("posfun(x = 1 - sum_F, eps = 0.001)", code, fixed = TRUE)
    stopifnot(length(i) == 1L, grepl("lp_penalty <- lp_penalty + tmp$penalty", code[i + 1L], fixed = TRUE))
    code[i] = "for (a in seq_len(n_age)) lp_penalty <- lp_penalty + posfun(x = 0.95 - sum(h_rate_fa[, a]), eps = 0.001)$penalty"
    code[i + 1L] = ""
    utils::assignInNamespace("do_dynamics", eval(parse(text = code), environment(f)), "opal")
}

# Selectivity by length kept by length
#   opal reduces s_f(l) to s_fa = sum_l P(l | a) s_f(l). That is right for the numbers taken at age. But it then predicts the
#   lengths of the catch with P(l | a) and weighs the catch with the population's mean weight at age.
#   Here both use the lengths of the fish taken at age a:  P_f(l | a) = P(l | a) s_f(l) / s_fa
#     lengths of the catch      sum_a C_fa P_f(l | a)       (get_length_like())
#     mean weight of the catch  sum_l P_f(l | a) w(l)       (do_dynamics() for catch in weight, get_cpue_like() for indices in weight)
#   For fleets with selectivity by age s_f(l) = 1, that is opal as it is, except that w(l) replaces a given weight at age.
#   Not covered: weight compositions, opal_msy(), projections, and the reported weight_fya_mod (the population's).
# weight_at_length: function of the bins' mid lengths, in the units of the model's weight at age
opal_keep_length_curve = function(weight_at_length) {
    ns = asNamespace("opal")
    kept = new.env()                                                   # the last evaluation's key and weights, by fleet
    put = function(name, f) utils::assignInNamespace(name, f, "opal")
    with_kept = function(f) list2env(list(kept = kept), parent = environment(f))
    first_line = function(name, line) {
        f = get(name, ns)
        body(f) = as.call(c(as.name("{"), line, as.list(body(f))[-1]))
        environment(f) = with_kept(f)
        put(name, f)
    }
    average = ns$get_selectivity
    put("get_selectivity", function(data, par_sel, pla, len_mid, age_a = NULL) {
        "[<-" = RTMB::ADoverload("[<-")
        sel_fya = average(data, par_sel, pla, len_mid, age_a)
        forms = ns$.opal_option_names(data$sel_type_f, "sel_type_f", "get_selectivity", "sel_type_f", warn = FALSE)
        basis = ns$.validate_sel_basis(data$sel_basis_f, data$n_fishery)       # 1 length, 2 age
        key = vector("list", data$n_fishery)
        weight = array(0, dim = dim(sel_fya))
        for (f in seq_len(data$n_fishery)) {
            k = pla
            if (basis[f] == 1L) {
                k = pla * ns$sel_length(len_mid, par_sel[f, ], forms[f])
                s_a = sel_fya[f, 1, ] + 1e-12
                for (a in seq_len(data$n_age)) k[, a] = k[, a] / s_a[a]
            }
            key[[f]] = k
            w = c(t(k) %*% weight_at_length(len_mid))
            for (y in seq_len(data$n_year)) weight[f, y, ] = w
        }
        kept$key = key
        kept$weight = weight
        sel_fya
    })
    first_line("do_dynamics", quote(weight_fya <- kept$weight))
    first_line("get_cpue_like", quote(weight_fya <- kept$weight))
    f = ns$get_length_like
    code = deparse(f)
    i = grep("pred_yl <- .opal_matmul(catch_ya, t(pla))", code, fixed = TRUE)
    stopifnot(length(i) == 1L)
    code[i] = "pred_yl <- .opal_matmul(catch_ya, t(kept$key[[f]]))"
    put("get_length_like", eval(parse(text = code), with_kept(f)))
}
