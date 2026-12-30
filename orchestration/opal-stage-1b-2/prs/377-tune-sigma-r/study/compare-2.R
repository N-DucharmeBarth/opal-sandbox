rd <- function(d) do.call(rbind, lapply(list.files(d, full.names=TRUE), read.csv))
a <- rd("runs/gem"); b <- rd("runs/package"); af <- rd("runs/after")
m <- merge(a, b, by=c("sigma_true","info","rep","method"), suffixes=c("",".old")); m$d <- log(m$sigma/m$sigma.old)
cat("calls", nrow(m), "\n"); print(table(m$outcome, m$method))
print(m[m$outcome!="settled", c("sigma_true","info","rep","method","outcome","last","sigma.old","n_refits","n_refits.old")]); 
for (k in c("update","ss3")) { z <- m[m$method==k,]; cat(k, "|log diff| median", median(abs(z$d),na.rm=T), "max", max(abs(z$d),na.rm=T), " refits of search: before", mean(z$n_refits.old), "median",median(z$n_refits.old),"max",max(z$n_refits.old), " after", mean(z$n_refits),"median",median(z$n_refits),"max",max(z$n_refits)," all after",mean(z$n_all,na.rm=T)," sec before/after",mean(z$sec.old),mean(z$sec),"\n") }
print(head(m[order(-abs(m$d)), c("sigma_true","info","rep","method","sigma","sigma.old","d","several","several.old","n_refits","n_refits.old")], 14))
ss <- function(x) sprintf("%.1f (%.1f)", mean(x), sd(x)/sqrt(length(x)))
g <- m[m$outcome=="settled",]; print(do.call(rbind, by(g, list(g$method,g$info,g$sigma_true), function(z) data.frame(z[1,c("sigma_true","info","method")], n=nrow(z), bias=ss(100*(z$sigma/z$sigma_true-1)), B0=ss(100*(z$B0/z$B0_true-1)), refits=median(z$n_refits), se_max=round(max(z$approximate_se),3), no_se=sum(is.na(z$se_ls)), several=sum(z$several)))), row.names=FALSE)
s <- g[g$method=="ss3"&!is.na(g$se_ls),]; cat("ss3 with se", nrow(s), "interval holds", sum(abs(log(s$sigma/s$sigma_true))<1.96*s$se_ls), " approx interval all:", sum(abs(log(g$sigma/g$sigma_true))<1.96*g$approximate_se), "of", nrow(g), "\n")
print(table(m$several, m$several.old, useNA="ifany"))
st <- read.csv("opal-sandbox/orchestration/opal-stage-1b-2/prs/377-tune-sigma-r/study/opaka-replicates.csv"); print(names(st)); print(summary(g$d))
