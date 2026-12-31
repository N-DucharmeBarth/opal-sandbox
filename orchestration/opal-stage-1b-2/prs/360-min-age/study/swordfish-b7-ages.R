suppressMessages({library(data.table);library(magrittr);library(r4ss);library(yaml);pkgload::load_all("/home/user/opal",quiet=TRUE,helpers=FALSE)})
proj <- "/home/user/opal-sandbox"
invisible(sapply(list.files(file.path(proj,"shared/ss3-to-opal"),pattern="\\.[Rr]$",full.names=TRUE),source))
L <- readLines(file.path(proj,"case-studies/npo-swo/scripts/02-convert-fit-npo-swo-opal.r"))
from <- grep("cfg = ss3_read_config",L)[1]; to <- grep("lf_lambda = ifelse",L)[1]-1
proj_dir <- proj; dir_cfg <- file.path(proj,"case-studies/npo-swo/config"); variant<-"female"; ssfx<-""; sfx<-""
invisible(capture.output(eval(parse(text=L[from:to]))))
cat("converted: min_age", d$min_age, "A1", d$A1, "A2", d$A2, "n_age", d$n_age, "| SS3 ages of growth", cfg$growth$A1, cfg$growth$A2, "\n")
p <- converted$parameters; p <- p[intersect(names(p), .opal_legacy_parameter_order)]
fixed <- function(cfg) {cfg$parameters$estimate[] <- FALSE; cfg}
q <- function(x) suppressWarnings(suppressMessages(x))
imp <- fixed(q(opal_from_legacy(d, list(first_year=1975,dt=1), p)))
withCallingHandlers(invisible(suppressWarnings(opal_from_legacy(d,list(first_year=1975,dt=1),p))), message=function(m) if (inherits(m,"opal_legacy_growth_ages")) cat("said:",conditionMessage(m)) )
par <- function(cfg,name,v) {cfg$parameters$init[cfg$parameters$parameter==name] <- v; cfg}
# the tables without the record and the age of growth of the import: a configuration of its own, with the ages of SS3 themselves
tables <- function(cfg) {cfg$legacy <- NULL; cfg$settings <- cfg$settings[cfg$settings$setting != "growth_first_age", ]; cfg}
own <- tables(imp)
own <- par(par(own,"growth_ref_age_1",cfg$growth$A1),"growth_ref_age_2",cfg$growth$A2)
# the same with every age one step higher
one <- tables(imp); one$settings$value[[which(one$settings$setting=="min_age")]] <- 1
e <- lapply(list(import=imp,age0=own,step=one), function(x) q(opal_setup(x,engine="event_walk"))$engine_inputs)
print(sapply(e,function(x) unlist(c(x$options[c("first_age","first_growth_age")],x$constants[c("A1","A2")]))))
strip <- function(x) {x$options[c("first_age","first_growth_age")]<-NULL; x$constants[c("A1","A2")]<-NULL; x}
cat("inputs identical, age0/import:", identical(strip(e$age0),strip(e$import)), " step/import:", identical(strip(e$step),strip(e$import)),"\n")
C <- lapply(e,function(x).opal_engine_curves(x$parameters,x))
cat("curves identical:", identical(C$age0,C$import), identical(C$step,C$import),"\n")
w <- lapply(e,function(x).opal_engine(x$parameters,x))
cat("engine output identical:", identical(w$age0,w$import), identical(w$step,w$import),"\n")
print(rbind(opal=round(C$age0$biology[[1]]$length[,1],2), ss3_mid=round(converted_mid$ss3$rep$endgrowth$Len_Mid[1:16],2)))
s <- q(opal_setup(imp)); cat("0.2.0 engine runs the import:", !is.null(s$inputs), "\n")
s <- q(opal_setup(own)); cat("0.2.0 engine and age 0 of its own: inputs NULL", is.null(s$inputs), "\n")
for (n in names(w$import)) if (!identical(w$import[[n]], w$age0[[n]])) cat("differs:", n, "|", class(w$import[[n]])[1], "|", all.equal(w$import[[n]],w$age0[[n]]), "\n")
w2 <- .opal_engine(e$import$parameters,e$import); cat("same input twice identical:", identical(w2,w$import), "\n")
