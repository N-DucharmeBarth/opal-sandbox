b <- function(fun, old, new, n = 1L, file = "opal-estimates.R") list(file = file, fun = fun, old = old, new = new, n = n)
O<-"opal_estimates"; P<-".opal_estimates_hessian_pd"; I<-".opal_estimates_inform_se"; T_<-".opal_estimates_bound_text"
breaks <- list(
 a1_pd_not_blank=list(b(O,"if (not_pd || any(held)) {","if (any(held)) {")),
 a2_bound_not_blank=list(b(O,"if (not_pd || any(held)) {","if (not_pd) {")),
 a3_random_kept=list(b(O,"    random_se <- NULL\n  }\n  table","  }\n  table")),
 a4_only_held_blank=list(b(O,"    se[] <- NA_real_\n    random_se <- NULL","    if (not_pd) {se[] <- NA_real_; random_se <- NULL} else se[held] <- NA_real_")),
 b1_ignore_check=list(b(P,"if (!is.null(record) && is.logical","if (FALSE && is.logical")),
 b2_stale_check_used=list(b(P,"is.logical(record$metrics$positive_hessian) &&\n      .opal_validation_current(fit, \"fit\")","is.logical(record$metrics$positive_hessian)")),
 b3_ignore_pdHess_true=list(b(P,"if (isTRUE(sdreport$pdHess)) return(TRUE)","")),
 b4_only_pdHess=list(b(P,"if (isTRUE(sdreport$pdHess)) return(TRUE)","return(isTRUE(sdreport$pdHess))")),
 b5_full_hessian=list(b(P,"hessian[!active, !active, drop = FALSE]","hessian")),
 b6_held_not_active=list(b(P,"hessian[!active, !active, drop = FALSE]","hessian[!held, !held, drop = FALSE]")),
 b7_error_true=list(b(P,"error = function(e) FALSE)","error = function(e) TRUE)")),
 c1_no_side=list(b(T_,'"upper", "lower")\n','"lower", "upper")\n')),
 c2_engine_units=list(b(T_,"bound <- ifelse(is.na(bound), paste","bound <- ifelse(TRUE, paste")),
 c3_no_label=list(b(T_,"label <- ifelse(is.na(label) | label == names, names,","label <- ifelse(TRUE, names,")),
 c4_plural=list(b(T_,"one <- n == 1L","one <- TRUE")),
 c5_five=list(b(T_,"min(n, 5L)","min(n, 1L)")),
 c6_valid_when_notpd=list(b(T_,"if (not_pd) \"; then","if (FALSE) \"; then")),
 d1_false_not_quiet=list(b(O,"asked <- !isFALSE(sdreport) &&","asked <-")),
 d2_no_se_silent=list(b(I,"if (!not_pd && (!is.null(failure) || none)) {","if (FALSE) {")),
 d3_no_se_any_na=list(b(O,"none <- !any(is.finite(se)) && !any(is.finite(random_se))","none <- anyNA(se)")),
 d4_no_se_repeated=list(b(I,"if (!not_pd && (!is.null(failure) || none)) {","if (!is.null(failure) || none) {")),
 d5_none_with_held=list(b(O,"none && !any(held)","none")),
 e1_at_bound_near=list(b(O,".opal_estimates_at_bound(fit, par, sdreport) %in% TRUE","(par <= fit$bounds$lower + 1 | par >= fit$bounds$upper - 1)")),
 fix_exact=list(b(".opal_estimates_sdreport","RTMB::sdreport(obj, par.fixed = fit$fit$opt$par)","RTMB::sdreport(obj, par.fixed = fit$fit$opt$par, hessian.fixed = .opal_fit_hessian(obj, fit$fit$opt$par))"))
)
