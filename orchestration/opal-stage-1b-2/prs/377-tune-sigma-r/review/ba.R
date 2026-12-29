library(opal); for(h in list.files("head/tests/testthat","^helper",full.names=TRUE)) try(source(h),silent=TRUE)
i2<-tune_data(cv=.2); i2$map$log_sigma_r<-NULL; i2$data$priors<-c(i2$data$priors,list(list(type="normal",par1=log(.5),par2=.05,index=match("log_sigma_r",names(i2$parameters)))))
g<-suppressWarnings(suppressMessages(opal_fit(opal_obj(i2$data,i2$parameters,i2$map),newton_steps=5L,check=FALSE))); n<-0
r<-withCallingHandlers(suppressWarnings(opal_bias_adjust(g,max_refits=5,tolerance=1e-9,check=FALSE)),message=function(m){if(inherits(m,"opal_fit_sigma_r_estimated"))n<<-n+1;invokeRestart("muffleMessage")}); cat("bias_adjust n_refits",r$fit$diagnostics$bias_adjustment$n_refits,"messages",n,"\n")
