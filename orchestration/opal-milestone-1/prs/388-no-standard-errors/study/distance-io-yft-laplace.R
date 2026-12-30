r<-function(f)readRDS(paste0(f,".rds")); HE<-r("laplace-estimated")$hessian; HF<-r("laplace-fixed")$hessian
for(m in c("laplace-estimated","laplace-start-0.9","laplace-no-prior","laplace-fixed")){a<-r(paste0(m,"-nlminb"));b<-r(m);H<-if(m=="laplace-fixed")HF else HE
 V<-solve(H);se<-sqrt(diag(V));stopifnot(length(se)==length(a$p));d<-abs(a$p-b$par)/se;k<-which.max(d)
 cat(sprintf("%-20s slope %.4f  distance %.5f (%s, se %.2f)  largest se %.2f  worst possible at slope 0.001 %.4f, at the slope it had %.4f\n",m,tail(a$trace$max_gradient,1),d[k],names(a$p)[k],se[k],max(se),max(colSums(abs(V))/se)*1e-3,max(colSums(abs(V))/se)*tail(a$trace$max_gradient,1)))}
