suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs()
x <- opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map))
fit <- opal_fit(x, check = TRUE, newton_steps = 5)
cat("interior: passes", fit$validation$fit$passes, "status", fit$validation$fit$metrics$status, "\n")
b <- fit$bounds
i <- which(names(b$upper) == "log_B0")
b$upper[i] <- fit$fit$opt$par[["log_B0"]] - 0.05
p <- inputs$parameters; p$log_B0 <- b$upper[i] - 0.1
y <- opal_build(opal_update(x, parameters = p, bounds = b))
w <- NULL
fy <- withCallingHandlers(opal_fit(y, check = TRUE, newton_steps = 5), warning = function(c) {
  w <<- c(w, paste(class(c)[1], conditionMessage(c))); invokeRestart("muffleWarning") })
m <- fy$validation$fit$metrics
cat("at bound: passes", fy$validation$fit$passes, "status", m$status,
    "max_gradient", m$max_gradient, "kkt", m$max_gradient_kkt,
    "pd", m$positive_hessian, "pd_full", m$positive_hessian_full, "\n")
print(m$at_bounds)
writeLines(w)
print(fy)
