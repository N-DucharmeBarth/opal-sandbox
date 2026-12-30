b <- function(fun, old, new, n = 1L, file = "opal-estimates.R") list(file = file, fun = fun, old = old, new = new, n = n)
O<-"opal_estimates"; P<-".opal_estimates_hessian_pd"; I<-".opal_estimates_inform_se"; T_<-".opal_estimates_bound_text"
C<-".opal_estimates_checked_pd"; S<-".opal_estimates_sdreport"
breaks <- list(
 n1_numeric_again=list(b(S,"hessian.fixed = hessian)","hessian.fixed = NULL)")),
 n2_second_hessian=list(b(S,'attr(report, "opal_hessian") <- hessian',"")),
 n3_given_trust_pdHess=list(b(P,"if (is.null(hessian) && !length(fit$random)) {","if (FALSE) {")),
 b2_stale=list(b(C,'!.opal_validation_current(fit, "fit")',"FALSE")),
 b1_ignore_check=list(b(P,"if (!is.null(checked)) return(checked)","")),
 b5_full=list(b(P,"hessian[!active, !active, drop = FALSE]","hessian")),
 b_always_pd=list(b(P,"  tryCatch(.opal_hessian_pd(","  return(TRUE); tryCatch(.opal_hessian_pd(")),
 e1_near=list(b(O,".opal_estimates_at_bound(fit, par, sdreport) %in% TRUE","(par <= fit$bounds$lower + .01 | par >= fit$bounds$upper - .01)")),
 a1=list(b(O,"if (not_pd || any(held)) {","if (any(held)) {")),
 a2=list(b(O,"if (not_pd || any(held)) {","if (not_pd) {")),
 a3=list(b(O,"    random_se <- NULL\n  }\n  table","  }\n  table")),
 m1_named_bounds=list(b(T_,"unname(b)[-","b[-")),
 m2_positions=list(b(T_,"which(held)","which(!held)")),
 m3_digits4=list(b(T_,"at_bounds, digits = 10","at_bounds, digits = 4")),
 m4_digits6=list(b(T_,"at_bounds, digits = 10","at_bounds, digits = 6")),
 m5_multi=list(b(".opal_deparse_positions",'paste0("c("','paste0("c(1, "')),
 f1_failed_checked=list(b(O,"isFALSE(.opal_estimates_checked_pd(fit))","FALSE")),
 u1_summary_stale=list(b("summary.opal_obj",'!is.null(fit_record) && .opal_validation_current(object, "fit") &&\n      isFALSE','!is.null(fit_record) &&\n      isFALSE',file="opal-object.R")),
 u2_summary_never=list(b("print.summary.opal_obj","if (isTRUE(x$hessian_not_pd))","if (FALSE)",file="opal-object.R"))
)
