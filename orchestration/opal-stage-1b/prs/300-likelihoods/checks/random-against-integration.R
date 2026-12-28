suppressMessages(devtools::load_all("/home/user/opal-300",quiet=TRUE)); library(testthat)
te<-new.env(parent=asNamespace("opal")); for(f in Sys.glob("/home/user/opal-300/tests/testthat/helper*.R")) sys.source(f,te)
for(e in parse("/home/user/opal-300/tests/testthat/test-spec-300-likelihoods.R")) if(is.call(e)&&identical(e[[1]],as.name("<-"))) eval(e,te)
got<-NULL; orig<-.opal_composition_residuals
rec<-function(data,p,theta,predict=NULL){ orig(data,p,theta,function(k){q<-predict(k); got<<-cbind(data$table[k,c("record","bin")],q); q})}
one<-function(d,label,s){ want<-te$s300_exact_re(s); with_mocked_bindings(te$s300_re_residuals(s),.opal_composition_residuals=rec,.package="opal")
 m<-merge(want,got,by.x=c("sample","bin"),by.y=c("record","bin")); L<-as.matrix(m[c("below","at","above")])
 lo<-.opal_tail_residual(L,rep(1,nrow(L))); hi<-.opal_tail_residual(L,rep(0,nrow(L))); lo[m$below==-Inf]<- -Inf; hi[m$above==-Inf]<-Inf
 dd<-abs(cbind(lo-m$low,hi-m$high)); dd[!is.finite(dd)]<-0
 cat(sprintf("%-22s %-12s largest difference %.4f (sample %d, normal scale up to %.2f); infinite ends agree %s\n",d,label,max(dd),m$sample[which.max(apply(dd,1,max))],max(abs(c(m$low,m$high))[is.finite(c(m$low,m$high))]),identical(is.finite(c(lo,hi)),is.finite(c(m$low,m$high))|FALSE)))}
o<-te$s300_of_u; th<-te$s300_three; dx<-te$s300_dir_x; dm<-"dirichlet_multinomial"
set.seed(1)
one("multinomial","ordinary",th("multinomial")); one("multinomial","outlier",list(o(c(3,5,2)),o(c(2,8,20)),o(c(4,4,2)))); one("multinomial","exhausted",list(o(c(10,0,0)),o(c(0,0,10)),o(c(4,4,2))))
one(dm,"ordinary",th(dm,20)); one(dm,"outlier",th(dm,20,list(c(3,5,2),c(2,8,20),c(4,4,2)))); one(dm,"0 and n",th(dm,.5,list(c(0,7,3),c(10,0,0),c(2,5,3))))
one("dirichlet","ordinary",th("dirichlet",3,dx)); one("dirichlet","outlier",th("dirichlet",3,list(dx[[1]],c(.02,.08,.9),dx[[3]])))
y<-1+.7+.2*c(.5,-1,6,0,-.3); dd<-abs(te$s300_index_residuals(y,.2,mu=1)-te$s300_index_exact(y,.2,1)); cat("index ordinary",max(dd[-3]),"outlier",dd[3],"exact",te$s300_index_exact(y,.2,1)[3],"\n")
