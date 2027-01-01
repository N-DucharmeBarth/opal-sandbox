suppressMessages(devtools::load_all("/home/user/opal",quiet=TRUE))
S<-"/tmp/claude-0/s/568161312862/scratchpad/t/"
mk<-function(m,random=FALSE){cfg<-setup_legacy_config(m)
 if(random){ i<-cfg$parameters$parameter=="recruitment_deviation"&cfg$parameters$estimate; cfg$parameters$random[i]<-TRUE }
 suppressWarnings(suppressMessages(opal_obj(opal_setup(cfg,engine="event_walk"))))}
