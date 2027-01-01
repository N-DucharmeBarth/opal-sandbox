# One draw of the random effects given all data (Laplace), then the exact residuals at that draw.
# draw_effects(): the draw and, for its quality, log importance weights of `m` draws.
draw_effects<-function(inputs,parameters,m=0,pick=FALSE){ ob<-.opal_with_tape_settings(.opal_engine_object(inputs,.opal_engine_objective,parameters,silent=TRUE)); t0<-proc.time()[3]; ob$fn(ob$par); t1<-proc.time()[3]
 r<-ob$env$random; best<-ob$env$last.par; H<-ob$env$spHess(best,random=TRUE); C<-Matrix::Cholesky(H,LDL=FALSE,perm=TRUE)
 k<-max(m,1); z<-matrix(rnorm(length(r)*k),length(r)); u<-best[r]+as.matrix(Matrix::solve(C,Matrix::solve(C,z,system="Lt"),system="Pt")); full<-best; full[r]<-u[,1]
 out<-list(parameters=ob$env$parList(par=full),seconds=c(inner=t1-t0,draw=proc.time()[3]-t1))
 if(m){ f<-function(j){p<-best;p[r]<-u[,j];-as.numeric(ob$env$f(p))}; out$lw<-vapply(seq_len(m),f,1)+colSums(z^2)/2; if(pick){full[r]<-u[,sample(m,1,prob=exp(out$lw-max(out$lw)))]; out$parameters<-ob$env$parList(par=full)} }
 out}
draw_residuals<-function(inputs,parameters,indices,seed=NULL,m=0){ if(!is.null(seed)) set.seed(seed); d<-draw_effects(inputs,parameters,m,m>0); inputs$random<-character(); I<-.opal_index_residuals(inputs,d$parameters,indices); C<-if(nrow(inputs$composition_records)) suppressWarnings(suppressMessages(.opal_engine_composition_residuals(inputs,NULL,d$parameters))); list(index=I,composition=C,parameters=d$parameters,seconds=d$seconds)}
ess<-function(lw){w<-exp(lw-max(lw));sum(w)^2/sum(w^2)/length(w)}
