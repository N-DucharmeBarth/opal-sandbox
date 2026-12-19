a <- readRDS("/tmp/rv/meas-lib-dev.rds"); b <- readRDS("/tmp/rv/meas-lib-fx.rds")
for (k in names(a)) {
  cat(sprintf("%-6s fit identical: %s | identity identical: %s | attach field: %s | check passes %s/%s | object.size %d vs %d | serialized %d vs %d | time %.1f vs %.1f s | max mem %.0f vs %.0f Mb\n",
    k, identical(a[[k]]$fit, b[[k]]$fit), identical(a[[k]]$identity, b[[k]]$identity),
    if (is.null(b[[k]]$fit$diagnostics$optimisation$attach)) "absent" else "PRESENT",
    a[[k]]$validation_passes, b[[k]]$validation_passes,
    as.integer(a[[k]]$size), as.integer(b[[k]]$size), a[[k]]$ser, b[[k]]$ser, a[[k]]$time, b[[k]]$time, a[[k]]$maxmem, b[[k]]$maxmem))
}
