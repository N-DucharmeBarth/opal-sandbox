library(ggplot2); X <- list("Catchability constant"=readRDS("trend0.rds"), "Catchability grows 3% a year from 1990"=readRDS("trend0.03.rds"))
top <- "Recruitment deviations"; low <- "Unfished spawning biomass\nwith these deviations, relative to B0"; Y <- list(readRDS("dyn0.rds"),readRDS("dyn0.03.rds")); names(Y) <- names(X)
R <- do.call(rbind,lapply(names(X),function(n) {x <- X[[n]]; fit <- arima(x$r$estimate,order=c(1,0,0),xreg=x$r$year-1986); data.frame(year=x$r$year,v=x$r$estimate,se=x$r$se,trend=fit$coef[2]+fit$coef[3]*(x$r$year-1986),p=x$par1,informed=x$r$se<.8*x$sr,n=n,row=top)}))
R$flag <- ifelse(R$p>=.1,"no trend",ifelse(R$trend>0|TRUE,"trend, p < 0.1",""))
Zz <- list(readRDS("zero0.rds"),readRDS("zero0.03.rds")); names(Zz) <- names(X)
Z <- do.call(rbind,lapply(names(X),function(n) data.frame(year=Y[[n]]$year,v=Zz[[n]][seq_len(nrow(Y[[n]]))],n=n,row=low)))
S <- do.call(rbind,lapply(names(X),function(n) data.frame(year=Y[[n]]$year,v=Y[[n]]$unf/Y[[n]]$b0,n=n,row=low)))
L <- do.call(rbind,lapply(names(X),function(n) {x <- X[[n]]; data.frame(n=n,row=top,year=1949,v=1.95,t=sprintf("trend %+.2f per 10 years, p = %.3f   autocorrelation %.2f\nSD %.2f (sigma_r %.2f)",x$slope,x$par1,x$ac,x$sd,x$sr))}))
f <- function(d) {d$n <- factor(d$n,names(X)); d$row <- factor(d$row,c(top,low)); d}; R <- f(R); S <- f(S); Z <- f(Z); S$z <- Z$v; L <- f(L)
p <- ggplot(R,aes(year,v)) + geom_hline(data=f(data.frame(n=names(X),row=top)),aes(yintercept=0),colour="grey60",linetype=2) +
 geom_linerange(aes(ymin=v-1.96*se,ymax=v+1.96*se,alpha=informed),colour="grey45") + geom_point(aes(alpha=informed),size=1.5) + scale_alpha_manual(values=c(.25,1),guide="none") +
 geom_line(aes(y=trend,colour=flag),linewidth=1.1) + scale_colour_manual(NULL,values=c("no trend"="grey20","trend, p < 0.1"="#D92208")) +
 geom_text(data=L,aes(label=t),hjust=0,size=3.1,vjust=1) + geom_ribbon(data=S,aes(ymin=z,ymax=v),fill="#0181C3",alpha=.2) + geom_line(data=Z,colour="grey25",linewidth=.7) + geom_line(data=S,colour="#0181C3",linewidth=.9) + geom_hline(data=f(data.frame(n=names(X),row=low)),aes(yintercept=1),colour="grey40",linetype=2) +
 geom_blank(data=f(data.frame(n=names(X),row=low,year=1990,v=0))) +
 facet_grid(row~n,scales="free_y",switch="y") + theme_bw(base_size=12) + theme(legend.position="bottom",strip.placement="outside",strip.background.y=element_blank(),panel.grid.minor=element_blank()) + labs(x=NULL,y=NULL,caption="Points: estimates with 95% interval; pale where the data say little about that year.\nBelow: the stock as it would be without any fishing. Blue: with the deviations;\ndark: the same model with all deviations 0. The area between them is what the deviations do. Dashed: B0.")
ggsave("trend3.png",p,width=10.5,height=6.8,dpi=130)
