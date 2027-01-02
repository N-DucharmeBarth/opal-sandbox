source(file.path(commandArgs(TRUE)[1],"fits.R")); V<-commandArgs(TRUE)[2]
i<-switch(V,today=make(),growth=make(growth=TRUE),"growth+ramp"=make(growth=TRUE,ramp=TRUE),"error 0.1"=make(growth=TRUE,ramp=TRUE,cpue=c(.1,.1),seed=433),"error 0.2/0.15"=make(growth=TRUE,ramp=TRUE,cpue=c(.2,.15),seed=433),march=make("574fd74f",TRUE,TRUE,se=TRUE),"march old growth"=make("574fd74f",se=TRUE))
for(e in c("0.2.0","event_walk")){ z<-tryCatch(fit(i,e),error=function(x)x); if(inherits(z,"error")){cat(V,e,"ERROR",conditionMessage(z),"\n");next}
 if(e=="0.2.0"&&V=="today") {cat(names(z$r),"\n")}
 cat(sprintf("%s | %s | obj %.3f | grad %.1e | B0 %.1f | SSB 1949 %.0f 1950 %.0f 2023 %.0f | 2023/B0 %.4f 2023/1950 %.4f\n",V,e,z$obj,z$grad,z$b0,z$s[1],z$s[2],z$s[75],z$s[75]/z$b0,z$s[75]/z$s[2]))
 saveRDS(z[c("s","b0","obj","rec")],file.path(commandArgs(TRUE)[1],paste0("z_",gsub("[^a-z0-9]","",V),"_",substr(e,1,1),".rds"))) }
