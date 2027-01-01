suppressMessages({library(opal, lib.loc="lib"); library(ggplot2)}); q <- function(e) suppressMessages(suppressWarnings(e))
i <- opaka_quickstart_inputs(); cfg <- q(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1)))
run <- function(g) { c2 <- cfg; d <- c2$data$indices; k <- d$index=="index_1"; y0 <- 1990
 d$value[k] <- d$value[k]*(1+g)^pmax(0,d$year[k]-y0); set.seed(1); e <- rnorm(sum(k),0,.1); d$value[k] <- d$value[k]*exp(e); c2$data$indices <- d
 f <- q(opal_fit(opal_obj(opal_setup(c2,engine="event_walk")),newton_steps=3)); t <- get_index_fit(f); t <- t[t$index=="index_1",]; e <- opal_estimates(f)
 r <- e[grepl("^recruitment_deviation",e$label),]; r$year <- as.numeric(sub(".*\\[(\\d+).*","\\1",r$label)); list(t=t,r=r,b0=e$estimate[e$label=="B0"],obj=f$fit$opt$objective,ss=q(opal_data_weights(f))) }
A <- run(0); B <- run(.03)
for (n in c("A","B")) { X <- get(n); z <- log(X$t$observed/X$t$expected)/X$t$sd_log_total; y <- X$t$year; cat("##",n,"B0",round(X$b0),"SDNR",round(sd(z),2),"mean resid by period", paste(round(tapply(z,cut(y,c(1940,1989,2000,2011,2030)),mean),2),collapse=" "), "| recdev by period", paste(round(tapply(X$r$estimate,cut(X$r$year,c(1940,1979,1989,2000,2011,2030)),mean),2),collapse=" "),"\n") }
o <- function(X,n) rbind(data.frame(year=X$t$year,v=X$t$observed,what="Index: points observed, line expected",k="obs",n=n),data.frame(year=X$t$year,v=X$t$expected,what="Index: points observed, line expected",k="exp",n=n),data.frame(year=X$r$year,v=X$r$estimate,what="Recruitment deviations",k="rec",n=n))
D <- rbind(o(A,"Catchability constant"),o(B,"Catchability grows 3% a year from 1990"))
p <- ggplot(D,aes(year,v)) + geom_hline(data=data.frame(what="Recruitment deviations"),aes(yintercept=0),colour="grey60") + geom_point(data=D[D$k=="obs",],colour="grey40",size=1.6) + geom_line(data=D[D$k=="exp",],colour="#0181C3",linewidth=.9) + geom_col(data=D[D$k=="rec",],fill="#DB6015") + facet_grid(what~n,scales="free_y") + theme_bw(base_size=12)+labs(x=NULL,y=NULL)
ggsave("drift.png",p,width=10,height=6,dpi=130)
for (X in list(A,B)) {d <- opal_data_weights; }
cat("## bin lengths:", sapply(list(A,B), function(X) round(sum(as.data.frame(X$ss)$nll[as.data.frame(X$ss)$component=="length_composition"]),1)), " rec:", sapply(list(A,B), function(X) round(sum(as.data.frame(X$ss)$nll[as.data.frame(X$ss)$component=="recruitment"]),1)), "\n")
cat("## size of drift at the end", 1.03^(2023-1990), "expected B/A end", tail(B$t$expected,1)/tail(A$t$expected,1), "\n")
