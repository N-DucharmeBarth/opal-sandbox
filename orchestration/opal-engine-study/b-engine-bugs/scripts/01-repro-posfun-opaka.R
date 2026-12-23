# Bug 1 minimal reproduction: opaka (bundled), B0 scaled down so the catches exceed what the stock can supply.
source("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/scripts/00-common.R")
cat("opal", as.character(packageVersion("opal")), as.character(packageDescription("opal")$RemoteSha), "\n")
i <- opaka_quickstart_inputs(); x <- suppressMessages(suppressWarnings(opal_obj(i$data, i$parameters, i$map)))
obj <- opal_rtmb(x, fresh = TRUE)
p0 <- obj$par; res <- NULL
for (d in c(0, -0.5, -1, -1.5, -2, -3)) {
  p <- p0; p[names(p) == "log_B0"] <- p0[names(p0) == "log_B0"] + d
  res <- rbind(res, data.frame(dlogB0 = d, t(diag_obj(obj, p))))
}
print(res, digits = 6); write.csv(res, file.path(OUTD, paste0("01-repro-posfun-opaka-", basename(Sys.getenv("OPAL_LIB")), ".csv")), row.names = FALSE)
