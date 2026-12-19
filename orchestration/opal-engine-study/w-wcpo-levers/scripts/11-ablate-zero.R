# Step 3a: zero-cell skip on vs off (W_ZERO env var, one process each).
# Tape lines and median of 5 gradients of the joint (penalised) objective; 1-2 Laplace gradients (random-effect build, sigma_R free).
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
z <- getOption("opal.skip_zero_cells"); cat("zero-cell skip:", z, " load", load1(), "\n")
P <- readRDS(file.path(OUT, "11-pen-summary.rds"))$parameters
res <- list(zero_skip = z, load_start = load1())
oj <- pen_obj(P, M0); th <- oj$par; res$n_joint <- length(th)
res$obj_joint <- oj$fn(th)
res$tape_joint <- tape_lines(oj)
oj$gr(th)   # taping
tg <- sapply(1:5, function(i) system.time(oj$gr(th + rnorm(length(th), 0, 1e-8)))[[3]]); res$grad_joint_s <- tg; res$grad_joint_median <- median(tg)
cat(sprintf("joint: objective %.6f tape %d, gradients (s) %s median %.3f\n", res$obj_joint, res$tape_joint, paste(round(tg, 3), collapse = " "), median(tg)))
rm(oj); invisible(gc())
orr <- re_obj(P); r <- orr$env$random; res$n_random <- length(r); res$n_fixed_re <- length(orr$par)
t0 <- now(); v <- orr$fn(orr$par); res$sec_first_fn <- now() - t0; res$obj_laplace_start <- v
cat(sprintf("Laplace objective at warm start %.6f (first call incl. taping %.1f s, load %.2f)\n", v, res$sec_first_fn, load1()))
tl <- numeric(0); gl <- NULL
for (i in 1:2) { th2 <- orr$par * (1 + 1e-4 * i); t1 <- now(); vi <- orr$fn(th2); tf <- now() - t1; t2 <- now(); gi <- orr$gr(th2); tgr <- now() - t2
  tl <- rbind(tl, c(fn = tf, gr = tgr)); cat(sprintf("Laplace call %d: fn %.1f s, gr %.1f s, max|gr| %.3g, load %.2f\n", i, tf, tgr, max(abs(gi)), load1())) }
res$laplace_calls <- tl; res$laplace_gr_median <- median(tl[, "gr"]); res$laplace_fn_median <- median(tl[, "fn"])
res$tape_laplace_fn <- tryCatch({ tf <- tempfile(); sink(tf); RTMB::GetTape(orr)$print(); sink(); length(readLines(tf)) - 1 }, error = function(e) NA)
res$load_end <- load1(); res$hwm_mb <- hwm_mb()
saveRDS(res, file.path(OUT, sprintf("11-ablate-zero-%s.rds", if (z) "on" else "off")))
