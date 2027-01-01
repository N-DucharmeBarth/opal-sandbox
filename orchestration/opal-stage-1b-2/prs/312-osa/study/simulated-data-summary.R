r<-do.call(rbind,lapply(c("s-m.rds","s-d.rds"),readRDS)); cat("sets",length(unique(r$seed)),"\n"); print(table(r$kind,substr(r$reason,1,45)))
f<-function(z){z<-z[is.finite(z)];round(c(n=length(z),mean=mean(z),sd=sd(z),beyond2=100*mean(abs(z)>1.96),p=suppressWarnings(ks.test(z,"pnorm")$p.value)),3)}
r$group<-paste(ifelse(r$seed>=2000,"DM run:","MN run:"),r$kind); print(do.call(rbind,tapply(r$z,r$group,f)))
i<-grepl("averaged",r$kind); a<-do.call(rbind,tapply(r$z[i],r$id[i],f)); cat("by year, q averaged\n"); print(a)
m<-tapply(seq_len(sum(i)),r$seed[i],function(k){z<-r$z[i][k][-1]; cor(z[-1],z[-length(z)])}); cat("lag 1 correlation",mean(m,na.rm=TRUE),"se",sd(m,na.rm=TRUE)/sqrt(length(m)),"\n")
