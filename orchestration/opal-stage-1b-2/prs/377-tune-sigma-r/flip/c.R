f<-lapply(c(0,.055,.113),function(b)readRDS(paste0("full",b,".rds")));print(names(f[[1]]$r))
R<-lapply(f,`[[`,"r"); n<-Filter(function(k)is.numeric(R[[1]][[k]])&&length(R[[1]][[k]])%in%c(1,268:270),names(R[[1]]))
for(k in n){a<-R[[1]][[k]];m<-R[[2]][[k]];z<-R[[3]][[k]];d<-100*(z/a-1);i<-which.max(abs(d));cat(k,length(a),"max % change 0->.113:",signif(d[i],3),"at",i,"last",signif(tail(d,1),3),"\n")}
for(x in f)cat(x$x$fit$opt$objective,x$x$fit$parameters$rdev_y[c(201:203)],"\n")
se<-f[[1]]$x$fit; print(names(se))
