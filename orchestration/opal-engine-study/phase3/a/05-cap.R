# Step 5: inner solve when the harvest-rate cap binds. io-yft first 64 steps with the catch multiplied by k (k = 1: as
# observed; large k: the known catch exceeds what the states can supply, so the posfun cap is active), states started at
# the deterministic trajectory (itself capped) and, in a second run per k, shifted by -delta (too small for the catch).
.libPaths(c("/home/user/lib-proto", .libPaths()))
A <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a"
source(file.path(A, "common.R"))
set_compress(FALSE)
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.dyn = "lean",
        opal.proto.dyn_skip0 = TRUE, opal.proto.lik = "lean")
n <- as.integer(Sys.getenv("N", "64")); model <- paste0("trunc", n)
res <- list()
for (k in c(1, 3, 10, 30, 100)) {
  base <- base_inputs(model); base$data$catch_obs_ysf <- base$data$catch_obs_ysf * k
  options(opal.proto.state = "random")
  inp <- opal:::opal_proto_state_setup(base)
  inp$data <- opal:::opal_proto_stamp_data(inp$data, inp$map, inp$parameters)
  o <- state_obj(inp, TRUE); oj <- state_obj(inp, FALSE)
  rr <- o$env$random; p_start <- o$env$par
  jl <- function(x) replace(oj$par, grep("logN", names(oj$par)), x)
  for (delta in c(0, 1.5)) {
    ps <- p_start; ps[rr] <- ps[rr] - delta
    pen0 <- sum(oj$report(jl(ps[rr]))$lp_penalty)
    o$env$value.best <- Inf; o$env$last.par.best <- ps; o$env$last.par <- ps
    o$env$inner.control$trace <- TRUE
    tr <- capture.output(f <- try(o$fn(o$par), silent = TRUE))
    iters <- sum(grepl("^iter:", tr))
    ok <- is.finite(f)
    r <- list(catch_mult = k, delta = delta, start_penalty = pen0, inner_iters = iters, objective = if (ok) as.numeric(f) else NA)
    if (ok) {
      full <- o$env$last.par
      r$mode_penalty <- sum(oj$report(jl(full[rr]))$lp_penalty)
      H <- o$env$spHess(full, random = TRUE)
      ch <- try(Matrix::Cholesky(H, LDL = FALSE), silent = TRUE)
      r$H_pd <- !inherits(ch, "try-error"); r$min_diag <- min(Matrix::diag(H))
      r$max_inner_grad <- max(abs(o$env$f(full, order = 1)[rr]))
      r$max_hrate <- max(oj$report(jl(full[rr]))$hrate_ysa)
    } else { r$mode_penalty <- NA; r$H_pd <- NA; r$min_diag <- NA; r$max_inner_grad <- NA; r$max_hrate <- NA }
    res[[length(res) + 1]] <- as.data.frame(r); print(res[[length(res)]])
  }
}
out <- do.call(rbind, res); out$model <- model
write.csv(out, file.path(A, "output", paste0("cap-", model, ".csv")), row.names = FALSE)
