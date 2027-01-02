a<-commandArgs(TRUE); library(opal,lib.loc=file.path(a[1],"lib")); q<-function(x) suppressWarnings(suppressMessages(x))
set_source<-function(d){ if(is.null(d)) return(opaka_quickstart_inputs()); e<-new.env(); for(f in c("data","lf")) load(file.path(a[1],"old",d,paste0(f,".rda")),e)
 load("/home/user/opal-base/data/opaka_parameters.rda",e); e$opaka_data$sel_type_f<-opaka_data$sel_type_f; f<-opaka_quickstart_inputs; b<-body(f); b<-as.call(Filter(function(z) !grepl("utils::data",paste(deparse(z),collapse="")),as.list(b))); body(f)<-b; environment(f)<-list2env(as.list(e),parent=asNamespace("opal")); f()}
make<-function(source=NULL,growth=FALSE,ramp=FALSE,cpue=NULL,seed=NULL,se=NULL){ i<-q(set_source(source)); d<-i$data
 if(growth){d$A1<-1;d$A2<-44}
 if(ramp){b<-c(1931,1974,2021.88,2022.43); d$init_bias_adj_a<-get_bias_adj_vector(1949-d$age_a,TRUE,b,.869); d$bias_adj_y<-get_bias_adj_vector(1949+d$years,TRUE,b,.869)}
 if(!is.null(cpue)){set.seed(seed); s<-cpue[d$cpue_data$index]; d$cpue_data$value<-d$cpue_data$value*exp(rnorm(length(s),0,s)-0*s^2/2); i$parameters$log_cpue_tau<-log(cpue)}
 if(!is.null(se)) i$parameters$log_cpue_tau<-log(rep(1e-4,2))
 i$data<-d; i}
`%||%`<-function(a,b) if(is.null(a)) b else a
fit<-function(i,engine){ cfg<-q(opal_from_legacy(i$data,list(first_year=1949,dt=1),i$parameters,i$map)); o<-q(opal_obj(opal_setup(cfg,engine=engine))); f<-q(opal_fit(o,newton_steps=5L)); r<-opal_report(f); par<-f$fit$opt$par
 s<-if(engine=="0.2.0") r$spawning_biomass_y[1:75] else as.numeric(r$spawning_output)[1:75]
 b0<-exp(par[["log_B0"]]); 
 rec<-if(engine=="0.2.0") r$number_ysa[1:75,1,1] else NA
 p<-if(engine=="0.2.0") r$cpue_pred else NULL; list(f=f,r=r,s=s,b0=b0,obj=f$fit$opt$objective,grad=f$fit$diagnostics$max_gradient %||% NA,rec=rec)}
