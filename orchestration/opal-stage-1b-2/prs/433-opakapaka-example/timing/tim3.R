suppressMessages(library(opal, lib.loc="lib")); x <- readRDS("timx.rds"); inp <- x$engine_inputs; par <- x$fit$parameters
sb <- function(i, p=par) {w <- opal:::.opal_engine(p, i); as.numeric(w$spawning_output)}
half <- function(inp, at=.5) { ev <- inp$events; out <- do.call(rbind, lapply(split(ev, ev$step), function(z) {
  s <- z[z$kind=="survival",]; if(!nrow(s)) return(z); a <- s; a$fraction_end <- at; a$event <- NA; s$fraction <- at; r <- z$kind=="removal"; z$fraction[r] <- at
  rest <- z[z$kind!="survival",]; pre <- rest[rest$fraction==0,]; rem <- rest[rest$kind=="removal",]; post <- rest[rest$fraction==1,]; rbind(pre, a, rem, s, post)}))
  new <- seq_len(nrow(out)); old <- out$event; out$event <- new; map <- function(e) new[match(e, old)]; inp$events <- out; rownames(inp$events) <- NULL
  for (n in names(inp)) if (is.data.frame(inp[[n]]) && n!="events" && "event" %in% names(inp[[n]])) {inp[[n]]$event <- map(inp[[n]]$event)}
  inp }
a <- sb(inp); h <- half(inp); cat("tables with event:", names(Filter(function(t) is.data.frame(t) && "event" %in% names(t), inp)), "\n"); b <- sb(h); k <- c(2,20,42,60,75)
cat("same parameters, catch at start:", round(a[k]), "\n  catch mid-year:", round(b[k]), "\n ratio:", round(b[k]/a[k],3), "min", round(min(b/a),3), "\n")
fit <- function(i) {o <- RTMB::MakeADFun(function(p) opal:::.opal_engine_objective(p,i), par, map=x$map, silent=TRUE); r <- nlminb(x$fit$opt$par,o$fn,o$gr,lower=x$bounds$lower,upper=x$bounds$upper,control=list(eval.max=5000,iter.max=5000)); q <- o$env$parList(r$par); list(s=sb(i,q), B0=exp(q$log_B0), obj=r$objective, g=max(abs(o$gr(r$par))), q=q)}
f0 <- fit(inp); f1 <- fit(h); em <- opaka_truth$em$sprseries; om <- opaka_truth$om$sprseries; y <- 1949:2023; E <- em$SSB[match(y,em$Yr)]; O <- om$SSB[match(y,om$Yr)]
for (n in c("start","mid")) {f <- if(n=="start") f0 else f1; cat(n,"refit: B0",round(f$B0),"obj",round(f$obj,2),"grad",signif(f$g,2),"SSB",round(f$s[k]),"| mean ratio to em",round(mean(f$s[1:75]/E),3),"to om",round(mean(f$s[1:75]/O),3),"\n")}
cat("rule:", inp$options$length_within_age, "\n")
