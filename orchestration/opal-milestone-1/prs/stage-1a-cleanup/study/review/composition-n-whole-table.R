# Paths as used in the review: opal 59bd47ab checked out in /home/user/old and installed in /tmp/lo,
# 0fe438aa in /home/user/opal and /tmp/ln; run-break.R and breaks.R copied to /tmp/w (breaks.R by that name).
suppressMessages({library(testthat);library(opal,lib.loc="/tmp/ln")}); ns<-asNamespace("opal"); attach(ns,warn.conflicts=FALSE)
setwd("/home/user/opal/tests/testthat"); for(h in c("helper-opaka.R","helper-opal-setup.R")) source(h)
for (x in parse("test-setup-start-messages.R")) if (is.call(x) && identical(x[[1]],quote(`<-`))) eval(x, globalenv())
source("/tmp/w/breaks.R")
full<-setup_legacy_config("opal_baseline"); small<-baseline_small_cfg()
four<-function(cfg){ g<-function(c) any(grepl("large input sample sizes",capture_messages(get(".opal_setup_message_composition_n",ns)(c))))
 r<-cfg$likelihood$component %in% c("length_composition","weight_composition"); o<-cfg; a<-cfg;a$likelihood$var_adjust[r]<-1; b<-a;b$likelihood$var_adjust[r]<-1e6; d<-a;d$likelihood$n_cap[r]<-50
 c(default=g(o),one=g(a),adj1e6=g(b),cap50=g(d))}
keep<-list(a=get(".opal_setup_message_composition_n",ns),b=get(".opal_setup_composition_steps",ns))
for(br in c("none","m1","m2","m3","m4","m5","m6","m7")){
 assign(".opal_setup_message_composition_n",keep$a,globalenv())
 for(n in c(".opal_setup_message_composition_n",".opal_setup_composition_steps")){unlockBinding(n,ns);assign(n,keep[[if(n==".opal_setup_message_composition_n")"a" else "b"]],ns)}
 for(b in breaks[[br]]){t<-paste(readLines(file.path("/home/user/opal/R",b$file)),collapse="\n");t<-gsub(b$old,b$new,t,fixed=TRUE);for(x in parse(text=t))if(is.call(x)&&identical(x[[1]],quote(`<-`))&&identical(as.character(x[[2]]),b$fun))assign(b$fun,eval(x[[3]],ns),ns)}
 tm<-system.time(F<-four(full))[[3]]; cat(br,"whole:",F," small:",four(small)," secs whole x4",round(tm,2),"\n")}
