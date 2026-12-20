# Worker D: dyn = ops with catch = baranov_solve against dyn = walk (opakapaka, io-yft): does the operator walk
# apply natural mortality twice (Baranov's own Z includes M; ops's survival operator applies it again)?
.libPaths(c(Sys.getenv("D_LIB", "/home/user/lib-proto"), .libPaths()))
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
ev <- function(model, dyn, catch) {
  options(opal.proto.dyn = dyn, opal.proto.catch = catch)
  inp <- proto_inputs(model); ob <- proto_obj(inp)
  f <- ob$fn(ob$par); g <- ob$gr(ob$par); rp <- ob$report(ob$par)
  data.frame(model = model, dyn = dyn, catch = catch, fn = f, maxg = max(abs(g)),
             ssb_final = tail(rp$spawning_biomass_y, 1), N_y2_age5 = rp$number_ysa[2, 1, 5])
}
out <- do.call(rbind, lapply(c("opaka", "ioyft"), function(m) rbind(ev(m, "walk", "pope"), ev(m, "ops", "pope"),
  ev(m, "walk", "baranov_solve"), ev(m, "ops", "baranov_solve"))))
print(out, digits = 10)
write.csv(out, paste0("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output/baranov-ops-", Sys.getenv("D_TAG", "pre"), ".csv"), row.names = FALSE)
