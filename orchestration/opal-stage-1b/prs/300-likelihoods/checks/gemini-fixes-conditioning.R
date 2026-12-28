# The random effects of .opal_given_before() against those of RTMB's own oneStepPredict() object, by bin: whole engine, index series, three distributions, rdev_y and log_lf_tau random (review.md).
suppressMessages(pkgload::load_all("/home/user/opal-review300e",quiet=TRUE,helpers=FALSE)); library(testthat); D<-"/home/user/opal-review300e/tests/testthat"
for(f in list.files(D,"^helper-",full.names=TRUE)) try(source(f),silent=TRUE)
src<-readLines(file.path(D,"test-engine-objective.R")); ex<-parse(text=src); for(x in ex) if(is.call(x)&&identical(x[[1]],as.name("<-"))) eval(x)
cfg<-objective_config(); k<-grepl("composition",cfg$likelihood$component); print(cfg$likelihood[k,c("component","target","distribution","lambda")]); e<-engine_quiet(.opal_engine_inputs(cfg)); e$random<-c("rdev_y","log_lf_tau")
if(!all(is.finite(e$parameters$log_lf_tau))) e$random<-"rdev_y"
obj<-.opal_engine_object(e,.opal_engine_objective,silent=TRUE); par<-e$parameters
G<-get(".opal_given_before",asNamespace("opal")); at<-list(); O<-NULL; got<-NULL
r<-local({ with_mocked_bindings(suppressMessages(suppressWarnings(.opal_engine_composition_residuals(e,.opal_engine_objective,par))),
 .opal_given_before=function(inputs,objective,parameters,observed,data,expected){ out<-G(inputs,objective,parameters,observed,data,function(p){at[[length(at)+1]]<<-p; expected(p)}); got<<-list(data=data,inputs=inputs,objective=objective,observed=observed); out},
 .opal_predict_compositions=function(object,...) {O<<-object; function(k) data.frame(below=rep(0,length(k)),at=0,above=0,reason="")},.package="opal")})
t<-got$data$table; R<-got$data$records; j<-match(t$record,R$record); k<-which(t$reason==""&!is.na(R$dispersion[j])); cat("bins with a mode",length(k),"calls",length(at),"distributions",table(R$distribution),"random",e$random,"\n")
trace(TMB::tmbprofile,quote(options(nw=obj)),print=FALSE,where=asNamespace("TMB"))
n<-length(got$observed); invisible(suppressWarnings(RTMB::oneStepPredict(O,"comp_obs",method="oneStepGeneric",subset=1:n,discrete=FALSE,range=c(-Inf,Inf),ytol=.01,trace=FALSE))->z) |> try()
nw<-getOption("nw"); kp<-which(names(nw$par)=="_RTMB_keep_"); mx<-0
for(i in seq_along(k)){p<-nw$par; p[kp]<-as.numeric(seq_len(n)<t$cell[k[i]]); nw$fn(p); a<-nw$env$last.par[nw$env$random]; b<-unlist(at[[i]][e$random]); mx<-max(mx,abs(a-b[seq_along(b)]))}
cat("largest difference of the random effects:",mx,"; range over bins",range(sapply(at,function(p)p$rdev_y[1])),"\n")
