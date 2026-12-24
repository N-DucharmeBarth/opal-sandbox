suppressMessages(library(StanEstimators)); L<-list()
fn<-function(x){ L[[length(L)+1]]<<-x; -sum((x-c(9,2))^2)/2 }; gr<-function(x) -(x-c(9,2))
for(b in c(TRUE,FALSE)){ L<-list()
f<-stan_sample(fn,par_inits=c(9,2),grad_fun=gr,num_samples=5,num_warmup=5,num_chains=1,parallel_chains=1,refresh=0,seed=1,save_warmup=TRUE,
 lower=if(b) c(0,0) else -Inf,upper=if(b) c(10,40) else Inf)
cat("ZZ bounds",b,"\n"); for(i in 1:min(5,length(L))) cat("ZZ ",i,L[[i]],"\n")}
cat("ZZ",10*plogis(9),40*plogis(2),"\n"); 
