d <- readRDS("/tmp/rv/sim-lib-dev.rds"); f <- readRDS("/tmp/rv/sim-lib-fix.rds")
cat("FE simulate identical dev vs fix:", identical(d$sfe, f$sfe), "; FE objective identical:", identical(d$fe, f$fe), "; RE start objective identical:", identical(d$re, f$re), "\n")
