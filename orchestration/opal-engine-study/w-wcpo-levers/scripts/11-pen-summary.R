# Summarise step 1 and extract the warm start (penalised parameters, SE, Hessian-based scale)
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
r <- readRDS(file.path(OUT, "11-pen-fit-full.rds")); fit <- r$fit
P <- fit$fit$parameters; M <- fit$map
cat("map names:", paste(names(M), collapse = ","), "\n"); cat("sigma_R map:", paste(M$log_sigma_r, collapse = ","), "\n")
po <- pen_obj(P, M0); par <- po$par
obj_at <- po$fn(par); g <- po$gr(par)
cat(sprintf("penalised: objective %.6f, max|gradient| %.3g, n active %d, fit s %.1f\n", obj_at, max(abs(g)), length(par), r$sec))
cat("objective at stored opal_baseline_parameters:", format(pen_obj(P0, M0)$fn(pen_obj(P0, M0)$par), digits = 10), "\n")
H <- po$he(par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); cat("joint Hessian eig range", range(ev$values), " cond", max(ev$values) / min(ev$values), "\n")
saveRDS(list(parameters = P, objective = obj_at, max_gradient = max(abs(g)), sec = r$sec, load = r$load, sigma_R = exp(P$log_sigma_r), B0 = exp(P$log_B0),
             opt = fit$fit$opt[c("objective", "convergence", "iterations", "evaluations", "message")], elapsed = fit$fit$diagnostics$optimisation$elapsed, SE_joint_hessian_diag_inv = NULL),
        file.path(OUT, "11-pen-summary.rds"))
