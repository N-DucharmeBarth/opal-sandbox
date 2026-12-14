suppressMessages({library(testthat); library(opal)})
for (f in list.files("/home/user/wt-head/tests/testthat", "^helper", full.names = TRUE)) sys.source(f, envir = globalenv())
# N1: resealed identity matches
x <- small_opal_object_with <- NULL
x <- small_opal_object()
y <- unclass(x); y$makeadfun_args <- list(intern = TRUE); y$identity <- opal:::.opal_obj_identity(y)
cat("N1 identity matches after reseal:", opal:::.opal_obj_identity_matches(y), "\n")
# Legacy opal_fit path
fit <- opal_fit(opal_build(x), check = FALSE)
obj <- opal_rtmb(fit, fresh = TRUE)
leg <- tryCatch(opal_fit(data = fit$data, obj = obj, opt = fit$fit$opt, bounds = fit$bounds), error = function(e) e)
if (inherits(leg, "error")) { cat("legacy build failed:", conditionMessage(leg), "\n"); quit() }
cat("legacy class:", class(leg), "\n")
leg$makeadfun_args <- list(intern = TRUE)
f <- tempfile(fileext = ".rds"); s <- tryCatch(save_opal_fit(leg, f), error = function(e) {cat("save:", conditionMessage(e), "\n"); NULL}); if (is.null(s)) quit()
m <- tryCatch({opal_read(f); "NO ERROR"}, error = function(e) conditionMessage(e))
cat("opal_read(legacy):", m, "\n")
