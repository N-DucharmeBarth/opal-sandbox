b <- function(fun, old, new, n = 1L, file = "opal-estimates.R") list(file = file, fun = fun, old = old, new = new, n = n)
D<-".opal_estimates_distance"; O<-"opal_estimates"; A<-".opal_estimates_at_bound"
off<-b(O,"if (!is.null(short) && short$distance <= .opal_estimates_max_distance) short <- NULL","short <- NULL")
anyg<-b(A,"  .opal_kkt_held(par, gradient, fit$bounds$lower, fit$bounds$upper)\n}","  abs(gradient) > 1e-3\n}")
breaks <- list(
 d1_off=list(off),
 d2_full_block=list(b(D,"free <- which(!held)","free <- seq_along(par)")),
 d3_given_no_schur=list(b(D,"if (any(held)) {\n      v[free","if (FALSE) {\n      v[free")),
 d4_sum=list(b(D,"/ se\n","\n")),
 d5_given_skipped=list(b(D,"if (is.null(covariance)) return(NULL)",'if (is.null(attr(sdreport, "opal_hessian"))) return(NULL)')),
 d6_threshold1=list(b(O,"distance <= .opal_estimates_max_distance)","distance <= 0.45)")),
 d7_threshold001=list(b(O,"distance <= .opal_estimates_max_distance)","distance <= 0.01)")),
 d8_index=list(b(D,"index = free[[i]]","index = 1L")),
 d9_outside=list(b(O,"any(held) || any(outside) ||","any(held) ||")),
 d10_random_blank=list(b(O,"if (not_pd || any(held) || any(outside) || !is.null(short)","if (not_pd || any(held) || any(outside)")),
 h1_no_bound_msg=list(b(A,"  .opal_kkt_held(par, gradient, fit$bounds$lower, fit$bounds$upper)\n}","  rep(FALSE,length(par))\n}")),
 h2_nogradsign=list(b(A,"  .opal_kkt_held(par, gradient, fit$bounds$lower, fit$bounds$upper)\n}","  (par-fit$bounds$lower<1e-8|fit$bounds$upper-par<1e-8)\n}")),
 h2_off=list(b(A,"  .opal_kkt_held(par, gradient, fit$bounds$lower, fit$bounds$upper)\n}","  (par-fit$bounds$lower<1e-8|fit$bounds$upper-par<1e-8)\n}"),off),
 h1_off=list(b(A,"  .opal_kkt_held(par, gradient, fit$bounds$lower, fit$bounds$upper)\n}","  rep(FALSE,length(par))\n}"),off),
 g0_anygrad=list(anyg), g1_anygrad_off=list(anyg,off),
 g2_off=list(off)
)
