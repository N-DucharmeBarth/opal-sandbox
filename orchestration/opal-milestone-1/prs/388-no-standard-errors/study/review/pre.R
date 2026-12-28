suppressMessages({library(testthat);library(opal,lib.loc=Sys.getenv("OL","/tmp/l3"))}); ns<-asNamespace("opal"); attach(ns,warn.conflicts=FALSE)
setwd("/home/user/opal/tests/testthat"); for(h in list.files(pattern="^helper-(opaka|opal|spec-348|config|skip|syn)")) try(source(h),TRUE)
for(x in parse("test-estimates-no-se.R")) if(is.call(x)&&identical(x[[1]],quote(`<-`))) eval(x,globalenv())
q<-function(x) suppressMessages(suppressWarnings(x))
say<-function(lab,code){m<-character();w<-character();e<-tryCatch(withCallingHandlers(code,message=function(z){m<<-c(m,paste0("[",class(z)[1],"] ",trimws(conditionMessage(z))));invokeRestart("muffleMessage")},warning=function(z){w<<-c(w,conditionMessage(z));invokeRestart("muffleWarning")}),error=function(z) z)
 if(inherits(e,"error")) cat("##",lab,"-> ERROR",class(e)[1],conditionMessage(e),"\n") else cat("##",lab,": rows",nrow(e),"finite se",sum(is.finite(e$se)),"fixed",sum(is.finite(e$se[e$effect=="fixed"])),"random",sum(is.finite(e$se[e$effect=="random"])),"at_bound",paste(e$engine_name[e$at_bound%in%TRUE],collapse=","),"se_method",sum(!is.na(e$se_method)),"\n"); for(z in c(m,w)) cat("    ",substr(z,1,700),"\n"); invisible(e)}
