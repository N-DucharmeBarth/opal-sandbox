source("/tmp/w/pre.R"); part<-commandArgs(TRUE)[1]
S<-readRDS("/tmp/w/g/spec.rds"); cfg<-S$cfg
fitcfg<-function(cfg) q(opal_fit(q(opal_build(opal_obj(q(opal_setup(cfg))))),check=FALSE,newton_steps=10L))
nt<-function(m) {i<-regexpr("held at a bound: .*?\\)\\. The fit|held at a bound: .*?\\)\\.",m,perl=TRUE);regmatches(m,i)}
try1<-function(lab,cfgb,adv,mapname,el,shown=NULL){
 f<-tryCatch(fitcfg(cfgb),error=function(e){cat("##",lab,"fit error",conditionMessage(e),"\n");NULL}); if(is.null(f)) return()
 z<-no_se_message(opal_estimates(f),"opal_estimates_at_bound"); cat("##",lab,": held",paste(z$value$engine_name[z$value$at_bound%in%TRUE],collapse=","),"finite",sum(is.finite(z$value$se)),"\n   ",substr(z$text,1,330),"\n")
 v<-regmatches(z$text,regexpr("(?<=bound \\()[-0-9.e+]+",z$text,perl=TRUE)); if(!length(v)) v<-regmatches(z$text,regexpr("(?<=engine value )[-0-9.e+]+",z$text,perl=TRUE)); cat("    shown value",v,"\n")
 r<-tryCatch({y<-fitcfg(adv(cfgb,as.numeric(v)));no_se_message(opal_estimates(y),"opal_estimates_at_bound")},error=function(e){cat("    VERB advice error:",class(e)[1],substr(conditionMessage(e),1,300),"\n");NULL})
 if(!is.null(r)) cat("    verb: rows",nrow(r$value),"finite",sum(is.finite(r$value$se)),"msg",length(r$text),"\n")
 # map route, on the fitted object
 m<-f$map; k<-as.integer(m[[mapname]]); if(is.null(m[[mapname]])) k<-seq_along(f$parameters[[mapname]]); k[k%in%el]<-NA; m[[mapname]]<-factor(k)
 for(bb in c("bounds kept","bounds=NULL")){ r<-tryCatch({u<-if(bb=="bounds kept") q(opal_update(f,parameters=f$fit$parameters,map=m)) else q(opal_update(f,parameters=f$fit$parameters,map=m,bounds=NULL)); y<-q(opal_fit(q(opal_build(u)),check=FALSE,newton_steps=10L));no_se_message(opal_estimates(y),"opal_estimates_at_bound")},error=function(e){cat("    MAP (",bb,") error:",class(e)[1],substr(conditionMessage(e),1,250),"\n");NULL})
 if(!is.null(r)) cat("    map (",bb,"): rows",nrow(r$value),"finite",sum(is.finite(r$value$se)),"msg",length(r$text),substr(paste(r$text,collapse=""),1,150),"\n")}
}
if(part=="b0lo") try1("B0 lower 3456.789123",parameter_values(cfg,"B0",init=4000.123,lower=3456.789123,upper=1e6),function(c,v)parameter_values(c,"B0",init=v,estimate=FALSE),"log_B0",1)
if(part=="b0lo2") try1("B0 lower 3456.781",parameter_values(cfg,"B0",init=4000.123,lower=3456.789723,upper=1e6),function(c,v)parameter_values(c,"B0",init=v,estimate=FALSE),"log_B0",1)
if(part=="b0lo3") try1("B0 lower 3456.784 (rounds down)",parameter_values(cfg,"B0",init=4000.123,lower=3456.784,upper=1e6),function(c,v)parameter_values(c,"B0",init=v,estimate=FALSE),"log_B0",1)
if(part=="q") try1("q upper 0.95 (vector)",parameter_values(cfg,"catchability",version="CPUE north",init=0.9,lower=0.01,upper=0.95),function(c,v)parameter_values(c,"catchability",version="CPUE north",init=v,estimate=FALSE),"log_cpue_q",1)
if(part=="sel") try1("l50 upper 32",parameter_values(cfg,"selectivity",version="Long line A",slot="l50",init=31,upper=32),function(c,v)parameter_values(c,"selectivity",version="Long line A",slot="l50",init=v,estimate=FALSE),"par_sel",1)
if(part=="mir"){m<-q(vary(cfg,"selectivity_length","1",by=by_mirror("Long line A"))); try1("mirrored l50 upper 32",parameter_values(m,"selectivity",version="Long line A",slot="l50",init=31,upper=32),function(c,v)parameter_values(c,"selectivity",version="Long line A",slot="l50",init=v,estimate=FALSE),"par_sel",1)}
if(part=="two") {b<-parameter_values(cfg,"selectivity",version="Long line A",slot="l50",init=31,upper=32); b<-parameter_values(b,"catchability",init=0.9,lower=0.01,upper=0.95); try1("three held",b,function(c,v)parameter_values(parameter_values(c,"catchability",init=0.95,estimate=FALSE),"selectivity",version="Long line A",slot="l50",init=32,estimate=FALSE),"par_sel",1)}
if(part=="noinit") try1("verb without init (start 31, bound 32)",parameter_values(cfg,"selectivity",version="Long line A",slot="l50",init=20,upper=32),function(c,v){d<-parameter_values(c,"selectivity",version="Long line A",slot="l50",estimate=FALSE); y<-fitcfg(d); cat("    fixed at",y$fit$parameters$par_sel[1,1],"vs bound value in engine",.opal_sel_to_engine(32,"loc",60,1),"\n"); d},"par_sel",1)
