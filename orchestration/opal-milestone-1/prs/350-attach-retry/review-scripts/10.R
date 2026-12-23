library(opal, lib.loc = "/tmp/lib-pr")
for (h in list.files("/home/user/opal/tests/testthat", "^helper-(opal-fit|opal-object|opaka|synthetic|skip)\\.R$", full.names=TRUE)) source(h)
ns <- asNamespace("opal")
orig <- get("opal_fit", ns); state <- new.env(); state$k <- 0L
wrap <- function(...) { a <- list(...)
  if (!is.null(a$obj) && state$k > 0L) { state$k <- state$k - 1L; stop("forced attach failure") }
  orig(...) }
unlockBinding("opal_fit", ns); assign("opal_fit", wrap, ns)
x0 <- small_opal_object(); m <- x0$map; m$rdev_y <- NULL
n <- length(x0$parameters$rdev_y); cat("n rdev", n, "\n")
# shared and partly mapped-off random effects
m2 <- m; m2$rdev_y <- factor(c(1, 1, rep(NA, n - 2)))
xs <- opal_update(x0, map = m2, random = "rdev_y")
state$k <- 1L; r <- tryCatch(suppressWarnings(opal_fit(xs, check = FALSE)), error = function(e) e)
cat("shared/mapped RE, one forced failure:", if (inherits(r, "error")) conditionMessage(r) else paste("ok, obj", r$fit$opt$objective), "\n")
# both attempts fail
xr <- opal_update(x0, map = m, random = "rdev_y")
state$k <- 2L; r <- tryCatch(withCallingHandlers(suppressWarnings(opal_fit(xr, check = FALSE)), message = function(mm) cat("MSG:", conditionMessage(mm))), error = function(e) e)
cat("two forced failures ->", class(r)[1], ":", conditionMessage(r), "\n")
