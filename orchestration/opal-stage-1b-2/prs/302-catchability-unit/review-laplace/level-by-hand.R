# level term by hand: y = q + J u + e, u~N(0,sig2), in the small model at each B0 by numerical J of log V
sed<-readLines("/home/user/p/la/sim.R"); i<-grep("^make<-",sed)-1; commandArgs<-function(...)c("late","1","1",".6","115"); eval(parse(text=sed[1:i]))
set.seed(7005);eps0<-rnorm(ny,0,sig);V<-as.numeric(walk(log(tB0),eps0)$V[[2]])[16:30]; y<-log(.004*V)+rnorm(15,0,.25)
for(B in c(700,1000,2000,5000)){ f<-function(e,c) {v<-as.numeric(walk(log(B),e)$V[[2]])[16:30]; log(v)-if(c) log(mean(v)) else 0}
 r<-sapply(c(FALSE,TRUE),function(cc){J<-sapply(1:ny,function(k){d<-rep(0,ny);d[k]<-1e-4;(f(d,cc)-f(-d,cc))/2e-4}); S<-.25^2*diag(15)+sig^2*J%*%t(J); m<-f(rep(0,ny),cc); P<-solve(S); one<-rep(1,15); qh<-sum(P%*%(y-m))/sum(P); z<-y-m-qh; ml<-.5*determinant(S)$modulus+.5*sum(z*(P%*%z)); c(ml=ml,int=ml+.5*log(sum(P)),varq=1/sum(P))}); cat(B,"ML unc",r[1,1],"ML cen",r[1,2],"int unc",r[2,1],"int cen",r[2,2],"| SD of q given B0: unc",sqrt(r[3,1]),"cen",sqrt(r[3,2]),"\n")}
