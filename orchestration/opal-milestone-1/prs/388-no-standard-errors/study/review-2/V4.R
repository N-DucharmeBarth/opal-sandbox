source("/tmp/w/pre7.R"); g<-no_se_good(); print(q(opal_estimates(g))$se); z<-no_se_at(no_se_obj("log_cpue_q"),unname(g$fit$opt$par)+c(.2,0)); print(q(opal_estimates(z))$se)
