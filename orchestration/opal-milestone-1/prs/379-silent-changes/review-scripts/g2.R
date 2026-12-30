suppressMessages({devtools::load_all(Sys.getenv("DD"),quiet=TRUE); source("/home/user/opal/tests/testthat/helper-spec-379.R")}); t0<-Sys.time()
i<-spec379_quiet(opal_setup(spec379_config()))$inputs
out<-spec379_capture(opal_build(opal_obj(i$data,i$parameters,map=i$map,model="baseline")),"obj_bundled_map_unused")
cat(basename(Sys.getenv("DD")),"n",out$n,"names bounds only",grepl("so the bounds come from get_bounds()",out$text,fixed=TRUE),"map kept",identical(out$value$map,i$map),format(Sys.time()-t0),"\n")
