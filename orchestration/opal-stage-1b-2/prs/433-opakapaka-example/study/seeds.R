source(file.path(commandArgs(TRUE)[1],"fits.R")); k<-as.integer(commandArgs(TRUE)[2]); 
for(n in names(E<-list("0.1"=c(.1,.1),"0.2/0.15"=c(.2,.15)))) for(seed in k+4*(0:5)){ i<-make(growth=TRUE,ramp=TRUE,cpue=E[[n]],seed=seed); z<-tryCatch(fit(i,"event_walk"),error=function(e)e)
 if(inherits(z,"error")){cat("SEED",n,seed,"ERR",conditionMessage(z),"\n");next}
 cat("SEED",n,seed,sprintf("%.1f %.4f %.3f",z$b0,z$s[75]/z$b0,z$obj),"\n")}
