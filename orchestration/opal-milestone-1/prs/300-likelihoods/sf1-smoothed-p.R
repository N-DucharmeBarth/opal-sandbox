suppressMessages(pkgload::load_all("/home/user/opal-300", quiet=TRUE))
K <- 3
model <- function(samples, dist, theta, num, sd) {
  ns <- length(samples); dirichlet <- dist=="dirichlet"
  n <- ifelse(dirichlet, 1, sapply(samples,sum))
  rec <- data.frame(record=seq_len(ns), accumulator=seq_len(ns), n=n, scheme=1L, obs_start=K*(seq_len(ns)-1L)+1L, obs_end=K*seq_len(ns),
    distribution=dist, constant=0, constant_form="proportions", dispersion=ifelse(dist=="multinomial",NA,seq_len(ns)), biology=1L, lambda=1, fleet="f", type="length", year=seq_len(ns))
  rec[c("cells","log_norm")] <- .opal_composition_constants(samples, n, dirichlet)
  inputs <- list(schemes=list(list(rebin=diag(K))))
  data <- .opal_residual_data(rec, unlist(samples)); inputs$composition_records <- data$records; inputs$comp_obs <- data$comp_obs
  pof <- function(u) lapply(seq_len(ns), function(i){y<-num[[i]](u); y/sum(y)})
  th <- as.list(theta)
  make <- function(p) { inputs$composition_records$logit <- .opal_logits(data$records, data$comp_obs, p, th)
    o <- RTMB::MakeADFun(function(q){ comp_obs <- inputs$comp_obs; comp_obs <- RTMB::OBS(comp_obs)
      comps <- lapply(seq_len(ns), function(i){ y <- num[[i]](q$u); dim(y) <- c(K,1L); y})
      sum(.opal_composition_terms(comp_obs, list(compositions=comps, biology=list(list(key=diag(K)))), list(log_lf_tau=log(theta)), inputs)) - RTMB::dnorm(q$u,0,sd,log=TRUE)+q$fixed^2
    }, list(u=0,fixed=0), random="u", silent=TRUE)
    list(o=.opal_observe_logits(o, inputs$composition_records)) }
  o <- make(pof(0))$o; o$fn(); us <- o$env$last.par[["u"]]
  run <- function(u){ p <- pof(u); .opal_composition_residuals(data,p,th,.opal_predict_compositions(make(p)$o,data,p,th)) }
  list(us=us, run=run, pof=pof) }
RTMB::ADoverload; "c" <- RTMB::ADoverload("c")
cat("== case 2: far wrong count residual\n")
m <- model(list(c(970,15,15),c(90,0,10),c(30,485,485)), c("multinomial","dirichlet_multinomial","multinomial"), c(1,1,1),
 list(function(u) c(exp(u),1+0*u,1+0*u), function(u) c(exp(11*u),1+0*u,1+0*u), function(u) c(1+0*u,exp(-u),exp(-u))), 3)
cat("smoothed u", m$us, "\n"); set.seed(1); a <- m$run(m$us); set.seed(1); b <- m$run(3.85)
print(cbind(a[a$record==2,c("bin","residual","include","reason")], with_osa_u=b[b$record==2,"residual"]))
u <- seq(-15,15,length.out=60001); num2 <- cbind(exp(11*u),1,1); p2 <- num2/rowSums(num2)
lw <- dnorm(u,0,3,TRUE)+970*u-1000*log(exp(u)+2)+ {a1<-p2[,1];b1<-p2[,2]+p2[,3]; lbeta(90+a1,10+b1)-lbeta(a1,b1)}
w <- exp(lw-max(lw)); w <- w/sum(w); p0 <- exp(lbeta(p2[,2],10+p2[,3])-lbeta(p2[,2],p2[,3])); cat("exact P(X=0)", sum(w*p0), " upper limit of an exact residual", qnorm(sum(w*p0)),"\n")
cat("== case 1: later sample blanks an ordinary Dirichlet bin\n")
mk <- function(last) model(list(c(300,350,350), c(.3,.05,.65), last), c("multinomial","dirichlet","multinomial"), c(1,1,1),
 list(function(u) c(1+0*u,exp(-u),1+0*u), function(u) c(1+0*u,0.1*exp(-u),1+0*u), function(u) c(1+0*u,exp(-u),1+0*u)), 3)
for (l in list("ordinary later sample"=c(300,350,350), "strong later sample"=c(500000,20,500000))) { m <- mk(l); cat("smoothed u",m$us," conc bin 2:",m$pof(m$us)[[2]][2],"\n"); set.seed(1); r <- m$run(m$us); print(r[r$record==2,c("bin","residual","include","reason")]) }
