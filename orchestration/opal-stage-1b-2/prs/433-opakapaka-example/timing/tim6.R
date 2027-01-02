suppressMessages(library(opal, lib.loc="lib")); x <- readRDS("timx.rds"); inp <- x$engine_inputs; par <- x$fit$parameters
sb <- function(i, p=par) {w <- opal:::.opal_engine(p, i); as.numeric(w$spawning_output)}
half <- function(inp, at=.5) { ev <- inp$events; out <- do.call(rbind, lapply(split(ev, ev$step), function(z) {
  s <- z[z$kind=="survival",]; if(!nrow(s)) return(z); a <- s; a$fraction_end <- at; a$event <- NA; s$fraction <- at; r <- z$kind=="removal"; z$fraction[r] <- at
  rest <- z[z$kind!="survival",]; pre <- rest[rest$fraction==0,]; rem <- rest[rest$kind=="removal",]; post <- rest[rest$fraction==1,]; rbind(pre, a, rem, s, post)}))
  new <- seq_len(nrow(out)); old <- out$event; out$event <- new; map <- function(e) new[match(e, old)]; inp$events <- out; rownames(inp$events) <- NULL
  for (n in names(inp)) if (is.data.frame(inp[[n]]) && n!="events" && "event" %in% names(inp[[n]])) {inp[[n]]$event <- map(inp[[n]]$event)}
  inp }
h <- half(inp); w0 <- opal:::.opal_engine(par, inp); w1 <- opal:::.opal_engine(par, h); cat("names", names(w0), "\n")
u <- function(w) as.numeric(w$spawning_output_unfished); cat("unfished equal:", max(abs(u(w0)/u(w1)-1)), "\n")
cc <- tapply(x$config$data$catch$value, x$config$data$catch$year, sum); cat("catch:", round(cc[c("1950","1970","1980","1985","1988","1990","2000","2020")]), "\n")
s0 <- function(w) as.numeric(w$spawning_output); near <- opal:::.opal_engine(par, half(inp, 1e-9)); q <- opal:::.opal_engine(par, half(inp, .25)); k <- c(20,42,60,75)
cat("limit at 0:", max(abs(s0(near)/s0(w0)-1)), " quarter:", round((s0(q)/s0(w0))[k],3), " half:", round((s0(w1)/s0(w0))[k],3), "\n")
r <- opal_report(x); cat("M", x$config$parameters$init[x$config$parameters$parameter=="natural_mortality"][1:3], "\n")
# by hand, biomass only: what is lost by taking the catch half a year later, carried on with survival and no growth
M <- .135; d <- 0; D <- numeric(75); for (y in 1:75) {D[y] <- d; d <- d*exp(-M) + cc[y]*(exp(-M/2)-exp(-M))}; cat("by hand, biomass lost at the start of the year (t, no growth):", round(D[k]), " engine, spawning output:", round((s0(w0)-s0(w1))[k]), "\n")
