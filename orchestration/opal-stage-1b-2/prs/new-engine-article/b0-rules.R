suppressMessages(source("b0-model.R")); options(width=170)
f<-opal_fit(opal_obj(opal_setup(cfg,engine="event_walk")),newton_steps=5L); inp<-f$engine_inputs
o<-suppressMessages(opal_fit(opal_obj(opal_setup(cfg)),newton_steps=5L))
# positions of the commercial rows, whose prior 0.2.0 counts once more for the mirrored fleet
opts<-function(...) function(i){i$options<-modifyList(i$options,list(...));i}
cw<-weights(cfg,"length_composition","commercial",form="catch_weighted")
icw<-suppressMessages(opal_setup(cw,engine="event_walk"))$engine_inputs
S<-list(
 selectivity_within_age=opts(length_within_age="average"),
 prior_counted_for_each_mirrored_fleet=function(i){p<-i$priors;i$priors<-rbind(p,p[p$parameter=="par_sel"&p$position<=6,]);i},
 comp_constant_in_numbers=function(i){i$composition_records$constant_form[]<-"numbers";i},
 spawning_classes_all=opts(spawning_classes="all"),
 penalty_sum_of_rates=opts(penalty_reads="sum_of_rates"),
 catch_weighted=function(i) icw,
 tails_accumulate=opts(length_grid_tails="accumulate"))
run<-function(i,start=f$fit$opt$par){ ob<-RTMB::MakeADFun(function(p) opal:::.opal_engine_objective(p,i),f$parameters,map=f$map,silent=TRUE)
 r<-nlminb(start,ob$fn,ob$gr,lower=f$bounds$lower,upper=f$bounds$upper,control=list(eval.max=9999,iter.max=9999,rel.tol=1e-13))
 p<-r$par; for(k in 1:4){H<-ob$he(p);p<-p-solve(H,ob$gr(p)[1,])}
 bd<-any(p<=f$bounds$lower+1e-6|p>=f$bounds$upper-1e-6)
 list(p=p,ob=ob,row=data.frame(B0=exp(p[["log_B0"]]),objective=ob$fn(p),gradient=max(abs(ob$gr(p))),min_eig=min(eigen(H)$values),at_bound=bd))}
T<-list(none=run(inp)$row); for(n in names(S)) T[[paste("only",n)]]<-run(S[[n]](inp))$row
i<-icw; T[["plus catch_weighted"]]<-run(i)$row; for(n in names(S)[1:5]){i<-S[[n]](i); z<-run(i); T[[paste("plus",n)]]<-z$row}
oe<-opal_estimates(o); T[["engine 0.2.0"]]<-data.frame(B0=oe$estimate[oe$label=="B0"],objective=o$fit$opt$objective,gradient=o$validation$fit$metrics$max_gradient,min_eig=NA,at_bound=FALSE)
T<-do.call(rbind,T); print(T,digits=9)
# the old estimates on the new engine with all rules switched: constant difference?
ne<-opal_estimates(f); m<-match(ne$label,oe$label); op<-unname(o$fit$opt$par[m]); cat("order ok",!anyNA(m),"\n")
g<-function(v) as.numeric(z$ob$fn(v)); op2<-op
oo<-opal_rtmb(o,fresh=TRUE); e1<-f$fit$opt$par; back<-order(m)
cat("new(all switched) - old at two points:", g(op)-oo$fn(o$fit$opt$par), g(e1)-oo$fn(unname(e1)[back]),"\n")
