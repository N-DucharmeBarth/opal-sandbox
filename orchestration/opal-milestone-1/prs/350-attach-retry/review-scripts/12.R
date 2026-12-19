library(opal, lib.loc = "/tmp/lib-pr")
f <- readRDS("/tmp/rv/fit-lib-pr.rds"); g <- readRDS("/tmp/rv/fit-opaka-retried.rds")
cf <- suppressWarnings(suppressMessages(opal_check(f))); cg <- suppressWarnings(suppressMessages(opal_check(g)))
str(cf$validation$fit, max.level = 2, list.len = 8)
v <- function(z) { r <- z$validation$fit$result %||% z$validation$fit; unlist(r[vapply(r, function(e) is.atomic(e) && length(e) == 1, NA)]) }
print(cbind(plain = v(cf), retried = v(cg)))
