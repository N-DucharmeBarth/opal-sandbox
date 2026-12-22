.libPaths(c("/home/user/lib-proto", .libPaths()))
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
for (nm in c("ioyft","wcpo")) { out <- list()
 for (sch in c("default","mid")) { options(opal.proto.dyn="ops", opal.proto.ops_schedule=sch)
  inp <- proto_inputs(nm); ob <- proto_obj(inp); ob$fn(ob$par); r <- ob$report()
  sb <- r$spawning_biomass_y; cat(nm, sch, "obj", ob$fn(ob$par), "sb_last", tail(sb,1), "dep", tail(r$dynamic_depletion_y,1), "maxhrate", max(r$hrate_ysa), "penalty", r$lp_penalty %||% NA, "\n") } }
