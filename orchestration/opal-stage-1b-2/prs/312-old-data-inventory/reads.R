suppressMessages(devtools::load_all("opal",quiet=TRUE)); ns<-asNamespace("opal")
fn<-Filter(function(n) is.function(ns[[n]]), ls(ns,all.names=TRUE))
src<-list(); for(f in list.files("opal/R",full.names=TRUE,pattern="[.]R$")) for(e in as.list(parse(f,keep.source=FALSE))) if(is.call(e)&&as.character(e[[1]])[1]%in%c("<-","=")&&is.name(e[[2]])) src[[as.character(e[[2]])]]<-basename(f)
# names of the 0.2.0 data list and report, of the bundled models
dn<-character(); rn<-character(); for(m in list(list(opal::opaka_quickstart_inputs()))) dn<-c(dn,names(m[[1]]$data))
fit<-opal_read(system.file("extdata","opaka_quickstart_fit.rds",package="opal")); dn<-unique(c(dn,names(fit$data)))
rt<-suppressMessages(opal_rtmb(fit,fresh=TRUE)); rn<-names(rt$report())
dump<-list(dn=dn,rn=rn)
visit<-function(f){ hit<-list(data=character(),report=character(),acc=FALSE,repcall=FALSE)
 v<-function(e){ if(is.call(e)){ h<-if(is.name(e[[1]])) as.character(e[[1]]) else ""
  if(h==".opal_data_of") hit$acc<<-TRUE
  if(h%in%c("$","[[")&&length(e)>=3){ k<-e[[3]]; k<-if(is.character(k)||is.name(k)) as.character(k) else ""; b<-paste(deparse(e[[2]]),collapse="")
   if(grepl("(^|\\$)data$|^\\.opal_data_of",b)) hit$data<<-c(hit$data,k)
   if(grepl("(^|\\$)(report|rep|r)$|report\\(",b)&&k%in%rn) hit$report<<-c(hit$report,k)
   if(k=="report") hit$repcall<<-TRUE }
  for(i in seq_along(e)) if(!missing(e)) tryCatch(v(e[[i]]),error=function(x) NULL)} else if(is.pairlist(e)) for(i in seq_along(e)) tryCatch(v(e[[i]]),error=function(x)NULL)}
 v(body(f)); v(formals(f)); hit}
h<-lapply(mget(fn,ns),visit)
calls<-lapply(mget(fn,ns),function(f) intersect(.opal_code_names(f),fn))
ex<-intersect(getNamespaceExports("opal"),fn)
d<-data.frame(fn=fn,file=vapply(fn,function(n) src[[n]]%||%NA_character_,""),exported=fn%in%ex,
 data=vapply(h,function(x) paste(unique(intersect(x$data,dn)),collapse=" "),""),nd=vapply(h,function(x) length(intersect(x$data,dn)),1L),
 report=vapply(h,function(x) paste(unique(x$report),collapse=" "),""),acc=vapply(h,function(x) x$acc,NA),repcall=vapply(h,function(x)x$repcall,NA))
reach<-function(s){o<-s;t<-s;while(length(t)){n<-setdiff(unique(unlist(calls[t])),o);o<-c(o,n);t<-n};o}
saveRDS(list(d=d,calls=calls,ex=ex,dump=dump),"inventory.rds")
k<-d[d$nd>0|nzchar(d$report)|d$acc,]
k<-k[order(k$file,k$fn),]
for(i in seq_len(nrow(k))) cat(sprintf("%-28s %-38s %s%s data[%d]: %s | report: %s\n",k$file[i],k$fn[i],if(k$exported[i])"E" else "-",if(k$acc[i])"A" else "-",k$nd[i],substr(k$data[i],1,90),substr(k$report[i],1,70)))
