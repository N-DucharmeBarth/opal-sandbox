suppressMessages(library(opal, lib.loc="lib")); i <- opaka_quickstart_inputs(); cfg <- suppressMessages(opal_from_legacy(i$data,i$parameters,map=i$map,calendar=list(first_year=1949,dt=1)))
x <- suppressMessages(opal_fit(opal_obj(opal_setup(cfg,engine="event_walk")),newton_steps=3)); inp <- x$engine_inputs
cat("event columns:", names(inp$events), "\n"); print(head(inp$events,8)); print(table(inp$events$kind, inp$events$fraction))
cc <- cfg$data$catch; cat("catch", names(cc), "total by year mean", mean(tapply(cc[[grep("catch|value",names(cc))[1]]], cc$year, sum)), "\n")
saveRDS(x,"timx.rds"); r <- opal_report(x); cat("ssb", round(as.numeric(rowSums(as.matrix(r$spawning_output)))[c(1,20,42,60,75)]), "\n"); cat("max harvest", range(r$harvest_rate), "\n")
