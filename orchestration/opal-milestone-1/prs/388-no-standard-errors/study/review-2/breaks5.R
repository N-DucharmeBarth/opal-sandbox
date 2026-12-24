b <- function(fun, old, new, n = 1L, file = "opal-estimates.R") list(file = file, fun = fun, old = old, new = new, n = n)
O<-"opal_estimates"; M<-".opal_sdreport_matches"; X<-".opal_estimates_bound_text"; F<-".opal_check_failed_on"; J<-"opal-object.R"
breaks <- list(
 k1_ignored_random_blank=list(b(O,"if (not_pd || any(held) || !is.null(failure)) {","if (not_pd || any(held) || !is.null(failure) || ignored) {")),
 k2_no_fixed_values=list(b(M,"if (!.opal_sdreport_same_fixed(sdreport, fit)) return(FALSE)","")),
 k3_tol=list(b(M,"par, 1e-8)","par, 1e-6)")),
 k4_random_modes=list(b(M,"same(sdreport$par.random, modes, 1e-6)","TRUE")),
 k5_ignored_zero=list(b(O,"if (!ignored && !is.null(est)","if (!is.null(est)")),
 k6_judge=list(b(O,"judge <- own()","judge <- sdreport")),
 k7_side=list(b(X,'> 0, "lower", "upper")','> 0, "upper", "lower")')),
 k8_shared=list(b(X,'ifelse(is.na(shared), ""','ifelse(TRUE, ""')),
 k9_units=list(b(X,"moved[held] <- bound","")),
 f1_opt=list(b(F,'"the optimiser did not report convergence"',"NULL",file=J)),
 f2_grad=list(b(F,'if (large) paste("gradient above", format(tolerance))','NULL',file=J)),
 f3_bounds=list(b(F,'"parameters outside their bounds"','NULL',file=J)),
 f4_pop=list(b(F,'"population not valid"','NULL',file=J)),
 f5_bio=list(b(F,'"biology or catch checks"','NULL',file=J)),
 f6_stale=list(b(F,'!.opal_validation_current(object, "fit")',"FALSE",file=J))
)
