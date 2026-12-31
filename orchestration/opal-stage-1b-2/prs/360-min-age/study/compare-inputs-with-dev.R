# identical inputs, base library against the working copy: writes the inputs of a set of models
args <- commandArgs(TRUE); base <- args[1]=="base"
if (base) library(opal, lib.loc="/root/baselib") else suppressMessages(pkgload::load_all("/home/user/opal", quiet=TRUE, helpers=FALSE))
ns <- asNamespace("opal"); f <- function(n) get(n, ns)
dat <- opal_data(catch=data.frame(fleet="ll",year=2001:2012,value=seq(100,300,length.out=12),units="t"),
  indices=data.frame(index="cpue",fleet="ll",year=2001:2012,value=seq(1.5,.8,length.out=12),sd_log=.2))
out <- list(); q <- function(x) suppressWarnings(suppressMessages(x))
for (preset in c("default","legacy")) for (dt in c(1,1/4,1/12)) for (form in c("von_bertalanffy","richards","cessation")) for (var in c("cv","sd")) for (eq in c(TRUE,FALSE)) {
  if (dt<1 && preset=="legacy") next
  if (dt<.2 && form=="cessation" && var=="sd") next
  n <- if (dt==1) 8 else if (dt==1/4) 20 else 24
  g <- if (dt==1) c(L1=60,L2=150,k=.3,A1=1,A2=6) else c(Linf=170,k=.25,t0=-1.5)
  cfg <- q(opal_config(dat, dt=dt, catch_method="harvest_rate", preset=preset, length_bins=c(start=10,width=if(eq) 220/n else 5,count=if(eq) n else 44),
    biology=biology(natural_mortality=.4, growth=if(form=="richards") c(g,b=.5) else g, growth_cv=.1, maturity=c(age_50=3,age_95=5),
      length_weight=c(a=2e-5,b=3), steepness=.8, n_age=n, growth_form=form, growth_variability=var)))
  key <- paste(preset,round(dt,3),form,var,eq)
  s1 <- q(opal_setup(cfg)); s2 <- q(opal_setup(cfg, engine="event_walk"))
  p <- cfg$parameters
  if (!base) p <- f(".opal_fill_default_fecundity")(cfg)$parameters
  out[[key]] <- list(par=p, v6=s1$inputs, v7=s2$engine_inputs, names=s1$names)
}
q0 <- opaka_quickstart_inputs()
imp <- q(opal_from_legacy(q0$data, list(first_year=1949,dt=1), q0$parameters, q0$map))
s <- q(opal_setup(imp)); out$opaka <- list(imp=unclass(imp), v6=s$inputs, v7=q(opal_setup(imp,engine="event_walk"))$engine_inputs, names=s$names)
saveRDS(out, paste0("/tmp/inputs-",args[1],".rds"))
