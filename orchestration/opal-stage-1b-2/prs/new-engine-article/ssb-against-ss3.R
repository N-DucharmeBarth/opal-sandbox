library(opal); options(width=150)
source("b0-model.R"); fit_on<-function(e) opal_fit(opal_obj(suppressMessages(opal_setup(cfg,engine=e))),newton_steps=5L); new<-fit_on("event_walk"); old<-fit_on("0.2.0")
i<-opaka_quickstart_inputs(); cfg<-suppressMessages(opal_from_legacy(i$data,list(first_year=1949,dt=1),i$parameters,i$map))
q<-suppressMessages(opal_fit(opal_obj(opal_setup(cfg,engine="event_walk")),newton_steps=5L))
inp<-q$engine_inputs; inp$options$length_within_age<-"selected"
ob<-RTMB::MakeADFun(function(p){t<-opal:::.opal_engine_objective(p,inp);t},q$parameters,map=q$map,silent=TRUE)
r<-nlminb(q$fit$opt$par,ob$fn,ob$gr,lower=q$bounds$lower,upper=q$bounds$upper,control=list(eval.max=9999,iter.max=9999,rel.tol=1e-13)); p<-r$par; for(k in 1:3)p<-p-solve(ob$he(p),ob$gr(p)[1,])
cat("quickstart + new rule: obj",ob$fn(p)," was",q$fit$opt$objective," grad",max(abs(ob$gr(p))),"B0",exp(p[["log_B0"]]),"\n")
q2<-q; pl<-ob$env$parList(p); w<-opal:::.opal_engine(pl,inp)
S<-list(article_new=opal_report(new)$spawning_output[1:75],article_old=opal_report(old)$spawning_biomass_y[1:75],
 quick_average=opal_report(q)$spawning_output[1:75],quick_selected=as.numeric(w$spawning_output)[1:75])
for(z in c("om","em")){t<-opaka_truth[[z]]$sprseries; t<-t$SSB[match(1949:2023,t$Yr)]
 cat("==",z,"1949,1950,1990,2023:",round(t[c(1,2,42,75)]),"\n"); for(n in names(S)){s<-S[[n]]; r1<-s/t; d<-(s/s[2])/(t/t[2]); cat(sprintf("%-15s mean ratio %.3f (range %.3f-%.3f) | RMSE log %.3f | relative to 1950: RMSE log %.3f | final/1950 %.3f vs %.3f\n",n,mean(r1),min(r1),max(r1),sqrt(mean(log(r1)^2)),sqrt(mean(log(d)^2)),s[75]/s[2],t[75]/t[2]))}}
