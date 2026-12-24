source("/tmp/w/pre.R"); part<-commandArgs(TRUE)[1]; cfg<-readRDS("/tmp/w/g/spec.rds")$cfg
fitcfg<-function(cfg) q(opal_fit(q(opal_build(opal_obj(q(opal_setup(cfg))))),check=FALSE,newton_steps=10L))
SE<-list("selectivity",version="Long line A",slot="l50"); pv<-function(c,k,...) do.call(parameter_values,c(list(c),k,list(...)))
R<-switch(part,b0=list(pv(cfg,list("B0"),init=4000.123,lower=3456.78912345678,upper=1e6),list(list("B0")),list(log_B0=1)),
 b0up=list(pv(cfg,list("B0"),init=3000,lower=100,upper=3456.78912344321),list(list("B0")),list(log_B0=1)),
 sel=list(pv(cfg,SE,init=31,upper=32.12345678888),list(SE),list(par_sel=1)),
 selr=list(pv(cfg,SE,init=31,upper=32.12345678849),list(SE),list(par_sel=1)),
 mir={m<-q(vary(cfg,"selectivity_length","1",by=by_mirror("Long line A")));list(pv(m,SE,init=31,upper=32),list(SE),list(par_sel=1))},
 three={b<-pv(pv(cfg,SE,init=31,upper=32),list("catchability"),init=.9,lower=.01,upper=.95);list(b,NULL,list(par_sel=1,log_cpue_q=1:2))})
f<-fitcfg(R[[1]]); z<-no_se_message(opal_estimates(f),"opal_estimates_at_bound"); cat("##",part,"\n",z$text,"\n"); v<-as.numeric(regmatches(z$text,gregexpr("(?<=init = )[-0-9.e+]+",z$text,perl=TRUE))[[1]]); cat("inits",format(v,digits=15),"\n")
rep1<-function(lab,y){r<-no_se_message(opal_estimates(y),"opal_estimates_at_bound");cat(lab,"rows",nrow(r$value),"finite",sum(is.finite(r$value$se)),"msg",length(r$text),"dobj",y$fit$opt$objective-f$fit$opt$objective,"\n");r$value}
a<-tryCatch({c<-R[[1]]; if(part=="three"){ e<-z$value[z$value$at_bound%in%TRUE,]; for(i in seq_len(nrow(e))) c<- if(e$quantity[i]=="catchability"||grepl("cpue_q",e$engine_name[i])) parameter_values(c,"catchability",version=e$version[i],init=v[i],estimate=FALSE) else pv(c,SE,init=v[i],estimate=FALSE)} else c<-pv(c,R[[2]][[1]],init=v,estimate=FALSE); rep1("verb",fitcfg(c))},error=function(e){cat("verb ERROR",conditionMessage(e),"\n")})
b<-tryCatch({fit<-f; m<-f$map; for(n in names(R[[3]])){k<-if(is.null(m[[n]])) seq_along(f$parameters[[n]]) else as.integer(m[[n]]); k[k%in%R[[3]][[n]]]<-NA; m[[n]]<-factor(k)}
 bd<-eval(parse(text=regmatches(z$text,regexpr("lapply\\(fit\\$bounds, .*?\\]\\)",z$text,perl=TRUE)))); rep1("map",q(opal_fit(q(opal_build(opal_update(fit,parameters=fit$fit$parameters,map=m,bounds=bd))),check=FALSE,newton_steps=10L)))},error=function(e){cat("map ERROR",conditionMessage(e),"\n")})
if(is.data.frame(a)&&is.data.frame(b)) cat("se verb/map",range(a$se/b$se,na.rm=TRUE),"\n")
