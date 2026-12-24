source("/tmp/w/pre5.R"); cfg<-q(spec348_config()); a<-commandArgs(TRUE)[1]
if(a=="dn") cfg<-q(form(cfg,"selectivity_length","Long line A","double_normal"))
if(a=="mir") cfg<-q(vary(cfg,"selectivity_length","1",by=by_mirror("Long line A")))
pt<-as.data.frame(cfg$parameters); ok<-which(is.finite(pt$init)); cat(a,"rows",nrow(pt),"\n")
if(a=="base"){print(names(pt)); print(pt[,intersect(names(pt),c("quantity","parameter","version","target","slot","init","lower","upper","estimate"))])}
key<-function(i) c(list(pt$parameter[i]),Filter(function(v)!is.na(v),as.list(pt[i,intersect(c("version","target","slot"),names(pt))])))
for(i in ok) for(eps in c(1,1+1e-11)) { v<-pt$init[i]*eps; if(eps!=1&&a!="base") next
 lab<-paste(unlist(key(i)),collapse="/"); r<-tryCatch({
 c1<-q(do.call(parameter_values,c(list(cfg),key(i),list(init=v,lower=v,upper=v,estimate=TRUE)))); f<-q(spec348_attach(spec348_obj(c1)))
 z<-no_se_message(suppressMessages(opal_estimates(f,sdreport=q(spec348_sdreport(f))),classes="opal_estimates_hessian"),"opal_estimates_at_bound"); if(is.null(z$text)) "no at-bound message" else {
 ins<-no_se_inits(z$text); verb<-grepl("parameter_values",z$text); if(!verb) paste("MAP ADVICE:",substr(z$text,30,260)) else {
 c2<-tryCatch(q(do.call(parameter_values,c(list(cfg),key(i),list(init=ins[1],estimate=FALSE)))),error=function(e) e); if(inherits(c2,"error")) paste("VERB ERR init",format(ins,digits=17),conditionMessage(c2)) else {
 o<-tryCatch(q(spec348_obj(c2)),error=function(e) e); paste(if(inherits(o,"error")) paste("SETUP ERR",conditionMessage(o)) else "ok","n",length(ins),"rel",signif(ins[1]/v-1,2),substr(sub(".*held at a bound: ","",z$text),1,110))}}}},error=function(e) paste("CANNOT SET:",substr(conditionMessage(e),1,140)))
 cat(sprintf("%-60s %s %s\n",lab,if(eps==1)"" else "+",r))}
