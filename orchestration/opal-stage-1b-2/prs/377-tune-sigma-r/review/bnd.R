library(opal); for(h in list.files("head/tests/testthat","^helper",full.names=TRUE)) try(source(h),silent=TRUE); q<-function(e)suppressWarnings(suppressMessages(e))
i<-tune_data(sd=.9,seed=3); f<-q(tune_fit(i)); b<-f$bounds; b$upper[grep("rdev",names(b$upper))]<-.5; f2<-q(tune_fit(i,bounds=b))
z<-tryCatch(q(opal_tune_sigma_r(f2,"update",check=FALSE)),error=identity); print(tail(z$path,5)); cat(conditionMessage(z),"\n")
z<-tryCatch(q(opal_tune_sigma_r(f2,"update",max_refits=100,check=FALSE)),error=identity); cat(class(z)[1],nrow(z$path),"\n")
