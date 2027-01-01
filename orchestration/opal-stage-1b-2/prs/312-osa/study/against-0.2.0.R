source("common.R")
inputs<-opal_example_inputs(); data<-inputs$data; inputs$map$rdev_y<-NULL; data$sel_fa_external<-NULL; data$n_season<-1L; data$catch_obs_ysf<-data$catch_obs_ysf[,1L,,drop=FALSE]*0.2; data$cpue_data<-data$cpue_data[data$cpue_data$ts<=12L,]
data[c("wt_bin_start","wt_bin_width","n_wt")]<-list(1,1,3L)
steps<-data.frame(fishery=1L,year=2001:2012,month=1L,ts=1:12)[c(2,5,9),]
q<-function(x) suppressMessages(suppressWarnings(x))
data[grep("^wf_",names(data))]<-NULL
for(d in c("multinomial","dirichlet_multinomial")){ dd<-q(prep_lf_data(data,cbind(steps,`20`=c(3,0,5),`40`=9,`60`=c(4,6,0)),lf_switch=d))
 cfg<-q(opal_from_legacy(dd,list(first_year=2001,dt=1),inputs$parameters,inputs$map)); f<-cfg$parameters$parameter=="recruitment_deviation"&cfg$parameters$estimate; cfg$parameters$random[f]<-TRUE
 o<-q(opal_fit(opal_obj(opal_setup(cfg)),check=FALSE)); n<-q(opal_obj(opal_setup(cfg,engine="event_walk"))); n<-q(opal_fit(n,check=FALSE)); cat(d,"objectives",o$fit$opt$objective,n$fit$opt$objective,"\n")
 t1<-system.time(a<-opal_derived(q(opal_osa(o)),"osa")$residuals)[3]; t2<-system.time(b<-opal_derived(q(opal_osa(n)),"osa")$residuals)[3]; cat("s",t1,t2,"\n")
 i<-a$type=="cpue"; j<-b$type=="index"; ai<-a[i,][order(a$dataset[i],a$year[i]),]; bi<-b[j,][order(b$dataset[j],b$year[j]),]; print(summary(abs(ai$residual-bi$residual))); k<-which.max(abs(ai$residual-bi$residual)); print(c(ai$residual[k],bi$residual[k]))
 al<-a[a$type=="lf",]; bl<-b[b$type=="length",]; print(cbind(al[c("year","bin_lower","observed","residual","reason")],n=bl$residual,bl[c("fish","reason")]))}
