.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-369",.libPaths())); suppressMessages(library(opal)); options(warn=-1,width=150)
rd<-get(".opal_dm_rounding_read",asNamespace("opal"))
per<-function(data,prefix){ f<-function(n) data[[paste0(prefix,"_",n)]]
 fishery<-rep(as.integer(f("fishery_f")),f("n_f")); n<-as.numeric(unlist(f("n_fi"))); ni<-unlist(f("n_int_fi")); nb<-f("nbins_i"); if(is.null(nb)) nb<-(f("maxbin")-f("minbin")+1L)[fishery]
 x<-f("obs_flat"); k<-f("obs_ints"); s<-rep(seq_along(nb),nb); b<-unlist(lapply(nb,seq_len)); add<-f("addtocomp"); p<-pmax(x/rowsum(x,s)[s,1]*(1+nb[s]*add)-add,0)
 lost<-rowsum(p*(k==0),s)[,1]/rowsum(p,s)[,1]; lost[ni==0]<-NA
 # pooled within-fleet spread of the counts used against the proportions, about each sample's own mean, weighted by n
 S<-function(w){W<-rowsum(w,s)[,1]; m<-rowsum(w*b,s)[,1]/W; v<-rowsum(w*(b-m[s])^2,s)[,1]/W; v}
 vp<-S(p); vk<-S(as.numeric(k)); d<-data.frame(f=fishery,n,ni,lost,vp,vk); d<-d[d$ni>0,]
 do.call(rbind,lapply(split(d,d$f),function(z) data.frame(fleet=z$f[1],N=nrow(z),med_n=median(z$n),q50=median(z$lost),q75=unname(quantile(z$lost,.75)),frac5=mean(z$lost>.05),sd_change=100*(sqrt(sum(z$ni*z$vk)/sum(z$ni))/sqrt(sum(z$n*z$vp)/sum(z$n))-1))))}
q<-function(o,lab){o$now<-o$q50>.05; o$quarter<-o$q75>.05; cat("\n",lab,"\n"); print(format(o,digits=2),row.names=FALSE)}

d<-io_yft_data; d$lf_switch<-3L
r<-try(q(per(d,"lf"),"io_yft_data as stored (var_adjust 0.4 to 1.7)"))
E<-new.env(); fs<-c("opal_baseline_data"); data(list=fs,package="opal",envir=E); b<-E$opal_baseline_data; b$lf_switch<-3L;b$wf_switch<-3L
r<-try(q(per(b,"lf"),"opal_baseline lengths")); r<-try(q(per(b,"wf"),"opal_baseline weights"))
x<-io_yft_obs; str(x$compositions,max.level=1,list.len=20)
cat(grep("io_yft_obs",readLines("/tmp/claude-0/s/758324008892/scratchpad/wt369/tests/testthat/test-setup-start-messages.R"),value=TRUE)[1:12],sep="\n")
