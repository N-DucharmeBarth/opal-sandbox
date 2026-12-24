suppressMessages(pkgload::load_all(".",quiet=TRUE,helpers=FALSE,compile=FALSE))
x<-seq(15,105,10); m<-mean(x); s<-sd(x)
for(dx in c(-5,-1,-1e-3,0,1e-3,1,5)) cat("peak at first bin mid +",dx,": ",signif(sel_double_normal(x,c((x[1]+dx-m)/s,-4,log(400/s^2),log(900/s^2),-9,-9)),3),"\n")
q<-function(e)suppressWarnings(suppressMessages(e))
lo<-seq(10,100,10); mk<-function(cnt){d<-q(opal_data(fleets=data.frame(fleet="a",type="fishery",units="t"),catch=data.frame(fleet="a",year=2001:2006,value=100,units="t"),
 indices=data.frame(index="i",fleet="a",year=2001:2006,value=c(1,.95,.9,.9,.85,.8),sd_log=.2,units="t"),
 compositions=do.call(rbind,lapply(2001:2006,function(y)data.frame(fleet="a",type="length",year=y,bin_lower=lo,bin_upper=lo+10,count=cnt)))))
 b<-biology(natural_mortality=.2,growth=c(Linf=100,k=.2,t0=0),growth_cv=c(.1,.1),maturity=c(age_50=4,age_95=6),fecundity=1,length_weight=c(a=1e-5,b=3),steepness=.8,n_age=12)
 cf<-q(opal_config(d,dt=1,biology=b)); cf<-q(form(cf,"selectivity_length",form="double_normal")); st<-q(opal_setup(cf)); o<-q(opal_obj(st)); r<-try(q(opal_build(o)),silent=TRUE); if(inherits(r,"try-error"))return(cat("build:",conditionMessage(attr(r,"condition")),"\n")); t<-opal_rtmb(r); cat("objective at start:",t$fn(t$par)," gradient NaN:",sum(!is.finite(t$gr(t$par))),"\n"); f<-try(q(opal_fit(r)),silent=TRUE); cat(if(inherits(f,"try-error"))conditionMessage(attr(f,"condition")) else "fit ran","\n")}
cat("mode in 3rd bin: ");mk(c(5,20,40,30,20,10,5,3,2,1)); cat("mode in first bin: ");mk(c(40,30,20,10,8,6,4,3,2,1))
