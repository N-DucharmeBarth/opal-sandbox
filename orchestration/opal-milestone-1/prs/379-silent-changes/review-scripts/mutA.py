import shutil,os
src='/home/user/opal'
S='R/opal-silent-changes.R'
M={
'a0_none':[],
'a1_ownzero':[(S,'wanted <- fixed & (!(value %in% 0) | changed)','wanted <- fixed & !(value %in% 0)')],
'a2_ownfit':[(S,'wanted <- fixed & (!(value %in% 0) | changed)','wanted <- fixed')],
'a3_cfg_b':[(S,'take <- has & wanted & abs(have - fit_b) > 1e-12','take <- has & wanted & have %in% 0')],
'a4_listdown':[(S,'    pt$init[b[down]] <- 0\n','')],
'a5_listold':[(S,'up <- has & fixed & before %in% 0 & !(value','up <- has & fixed & !(value')],
'a6_default':[(S,'default <- if (initial) 0 else 1\n    source','default <- 0\n    source')],
'a7_quote':[(S,'encodeString(as.character(x), quote = "\\"")','sprintf("\\"%s\\"", x)')],
'a8_removal':[(S,'!(f %in% which(fit_data$removal_switch_f == 1))','TRUE')],
'a9_cfgused':[(S,'.opal_used_compositions(cfg, type)\n    if','comps$fleet[comps$type == type]\n    if')],
'b1_mixed':[(S,'if (length(unique(c(distribution, others))) > 1L) next','')],
'b2_group':[(S,'    x <- c(x, group = p$group[k])\n  }\n  args','  }\n  args')],
'b3_round':[(S,'if (all(same)) return(cfg)','same[] <- FALSE')],
'b4_which':[(S,'changes[which.max(abs(changes))]','changes[which.max(abs(b_all))]')],
'b5_added0':[(S,'if (added) p <- .opal_add_bias_rows(cfg, p)','if (added) { p <- .opal_add_bias_rows(cfg, p); rows <- which(p$parameter == parameter) }')],
'b6_advice':[(S,'if (x$name %in% c("bias_adj_y", "init_bias_adj_a")) {\n    initial','if (FALSE) {\n    initial')],
'b7_tail':[(S,'!(kind %in% c("unused", NA))\n      }, NA)','lay$index[i] <= sum(.opal_form_slots(ctx$sel_quantity[f], ctx$sel_form[f])$kind != "unused")\n      }, NA)')],
'b8_display':[(S,'slot[n] <- .opal_slot_display(slots$slot[p$index[k]], form[1L], p$quantity[k])','slot[n] <- slots$slot[p$index[k]]')],
'b9_unusedsaid':[(S,'said <- !(kind %in% "unused")','said <- rep(TRUE, length(kind))')],
'c1_moved':[(S,'p$init[b[freed | moved]] <- 1','p$init[b[freed]] <- 1')],
'c2_theta':[(S,'missing & fleets & fitted & isTRUE','unused(0) & fleets & fitted & isTRUE')],
'c3_plain':[(S,'plain <- isTRUE(all.equal(old[same], written[same], check.attributes = FALSE))','plain <- TRUE')],
'c4_init_state':[('R/opal-verbs.R','as.numeric(values != 0), dt','rep(1, k), dt')],
'c5_recruit':[('R/opal-verbs.R','rep(as.numeric(estimate), n_dev), dt','rep(1, n_dev), dt')],
'c6_priors':[('R/opal-verbs.R','if (!is.null(init)) cfg <- .opal_verb_move_priors(cfg, default_prior)','')],
'c7_setup':[('R/opal-setup.R','                            .opal_setup_message_bias_fixed,\n','')],
'c8_random_n':[(S,'} else nlevels(factor(map$par_sel))','} else 0L')],
'd1_supplied':[('R/opal-object.R','supplied <- c(map = !is.null(x$map), bounds = !is.null(x$bounds))','supplied <- c(map = FALSE, bounds = !is.null(x$bounds))')],
'd2_given':[('R/opal-object.R','identical(x$configuration$origins$parameters, "default"), given)','identical(x$configuration$origins$parameters, "default"))')],
'd3_defpar':[('R/opal-object.R','identical(x$configuration$origins$parameters, "default"), given)','FALSE, given)')],
'd4_modmap':[(S,'utils::modifyList(get_map(%s), %s), model','utils::modifyList(list(a = %s)[0], %s), model')],
'd5_nomsg':[('R/opal-object.R','if (!baseline_model && !all(supplied)','if (FALSE && !all(supplied)')],
}
M={k:M[k] for k in ['a8_removal','d1_supplied','d2_given','d3_defpar','d4_modmap','d5_nomsg']}
M['e1_kept']=[('R/opal-legacy.R','  .opal_init_kept_bias_message(b_kept)\n','')]
M['e2_heldfixed']=[(S,'& !pt$estimate[row])',')')]
M['e3_mapsupplied']=[('R/opal-object.R','supplied <- c(map = !is.null(x$map), bounds','supplied <- c(map = !is.null(x$map) && !is.null(x$bounds), bounds')]
M['e4_sayalways']=[('R/opal-object.R','if (!baseline_model && !all(supplied)','if (!all(supplied)')]
os.makedirs('/tmp/w/mA',exist_ok=True)
for k,e in M.items():
    d='/tmp/w/mA/'+k
    if os.path.exists(d): shutil.rmtree(d)
    shutil.copytree(src,d,ignore=shutil.ignore_patterns('.git','vignettes','dev','docs'))
    for f,a,b in e:
        t=open(d+'/'+f).read(); assert t.count(a)==1,(k,t.count(a)); open(d+'/'+f,'w').write(t.replace(a,b))
print(len(M))
