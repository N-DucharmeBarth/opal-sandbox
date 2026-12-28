lib <- Sys.getenv("L","/tmp/libfix"); suppressPackageStartupMessages(library(opal, lib.loc=lib)); library(data.table)
q <- function(e) suppressMessages(suppressWarnings(e))
msgs <- function(e, pat="") { m <- character(); r <- withCallingHandlers(tryCatch(e, error=function(z){cat("ERROR:",class(z)[1],conditionMessage(z),"\n");NULL}),
  message=function(x){ m <<- c(m, paste0("[",class(x)[1],"] ",trimws(conditionMessage(x)))); invokeRestart("muffleMessage")}, warning=function(w) invokeRestart("muffleWarning"))
  ids <- c("init_from_no_rows","verb_bias","verb_prior","setup_bias_adjustment_fixed","obj_bundled"); m <- if (pat=="") m[grepl(paste(ids,collapse="|"),m)] else m
  if (length(m)) cat(paste0("  MSG ",m,"\n"),sep="") else cat("  (no #379 message)\n"); invisible(r)}
set.seed(1)
mk <- function(fleets=c("LL","PS"), dt=1, years=2001:2015, idx=c("LL_cpue"), dev=TRUE, ...) {
 ct <- do.call(rbind,lapply(seq_along(fleets),function(i) data.frame(fleet=fleets[i],year=years,value=100*i*(1+0.3*sin(seq_along(years))),units="t")))
 ix <- do.call(rbind,lapply(idx,function(k) data.frame(index=k,fleet=fleets[1],year=years,value=exp(-0.03*seq_along(years)+0.1*cos(seq_along(years))),sd_log=0.2)))
 L <- seq(20,110,10)
 lf <- do.call(rbind,lapply(seq_along(fleets),function(i) do.call(rbind,lapply(years[seq(2,length(years),3)],function(y) data.frame(fleet=fleets[i],type="length",year=y,bin_lower=L,bin_upper=L+10,count=round(100*dnorm(L,60+10*i,15)*10))))))
 a <- list(...)
 list(ct=ct,ix=ix,lf=lf)
}
bio <- biology(natural_mortality=0.2,growth=c(Linf=100,k=0.2,t0=0),growth_cv=c(0.1,0.1),maturity=c(length_50=50,length_95=70),length_weight=c(a=1e-5,b=3),steepness=0.8)

base <- function(..., dt=1, data=list()) { d <- do.call(mk,data); q(opal_config(opal_data(catch=d$ct,indices=d$ix,compositions=d$lf),dt=dt,catch_method="harvest_rate",biology=bio,...)) }
P <- function(cfg, par) subset(cfg$parameters, parameter %in% par)[,c("parameter","version","target","index","init","estimate","prior","prior_par1","prior_par2","origin")]
fitit <- function(cfg, ...) q(opal_fit(opal_obj(opal_setup(cfg)), ...))
obj0 <- function(cfg) { x <- q(opal_build(opal_obj(q(opal_setup(cfg))))); x$build$objective }
# value and messages; run printed cfg calls
cap <- function(e){ m<-character(); v<-withCallingHandlers(e,message=function(x){if(grepl("init_from_no|init_from_bias_kept|verb_bias|verb_prior|setup_bias_adjustment_fixed|bundled",class(x)[1])) m<<-c(m,trimws(conditionMessage(x)));invokeRestart("muffleMessage")},warning=function(w)invokeRestart("muffleWarning")); if(length(m)) cat(paste0("  MSG ",m,"\n"),sep="") else cat("  (no message)\n"); list(v=v,m=m)}
printed <- function(m) { x<-regmatches(m,gregexpr("cfg <- [a-z_]+\\((?:[^()]|\\((?:[^()]|\\([^()]*\\))*\\))*\\)",m,perl=TRUE))[[1]]; x }
runp <- function(r){ e<-new.env(); e$cfg<-r$v; for(k in unlist(lapply(r$m,printed))){cat("  RUN",k,"\n"); z<-try(q(eval(parse(text=k),e)),silent=TRUE); if(inherits(z,"try-error")) cat("  FAILS",z)}; e$cfg}
bz <- function(cfg,p="recruitment_bias_adjustment") cfg$parameters$init[cfg$parameters$parameter==p]
ob <- function(cfg) tryCatch(obj0(cfg),error=function(e){cat("  ERR",conditionMessage(e),"\n");NA})
