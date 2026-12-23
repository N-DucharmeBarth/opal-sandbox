# P3b step 3: timing, memory and tape of one engine configuration. Run one process per configuration, alone on the machine.
# env: DATASET (wcpo | ioyft), P3_LABEL, P3_FIXED / P3_LIK / P3_SEL / P3_DYN flags, P3_LIB (default /home/user/p3-lib-all)
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
DS <- Sys.getenv("DATASET", "wcpo"); LAB <- Sys.getenv("P3_LABEL", "base")
if (DS == "ioyft") { D0 <- io_yft_data; P0 <- io_yft_parameters; M0 <- io_yft_map } else P0 <- readRDS(file.path(WIN, "11-pen-summary.rds"))$parameters
p3_set_fixed(P0, M0)
re_map2 <- function(M) { M$log_sigma_r <- NULL; M }
res <- list(dataset = DS, label = LAB, flags = Sys.getenv(c("P3_FIXED", "P3_LIK", "P3_SEL", "P3_DYN")), load_start = load1())
cat(sprintf("%s %s flags %s load %.2f\n", DS, LAB, paste(res$flags, collapse = ""), load1()))
t0 <- now(); oj <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P0, map = M0, silent = TRUE); res$build_joint_s <- now() - t0
th <- oj$par; res$objective_joint <- oj$fn(th); invisible(oj$gr(th))
tg <- sapply(1:5, function(i) system.time(oj$gr(th + rnorm(length(th), 0, 1e-9)))[[3]]); res$grad_joint_s <- tg; res$grad_joint_median <- median(tg)
cat(sprintf("joint: build %.1f s, objective %.9g, gradient median %.4f s (%s), load %.2f\n", res$build_joint_s, res$objective_joint, median(tg), paste(round(tg, 4), collapse = " "), load1()))
res$hwm_joint_mb <- hwm_mb(); res$tape_joint <- tape_lines(oj); cat("tape lines", res$tape_joint, "\n"); rm(oj); invisible(gc())
# Laplace build, random effects rdev_y
t0 <- now(); M2 <- re_map2(M0); p3_set_fixed(P0, M2); orr <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P0, map = M2, random = "rdev_y", silent = TRUE); res$build_laplace_s <- now() - t0
res$n_random <- length(orr$env$random); res$n_fixed <- length(orr$par)
t0 <- now(); v <- orr$fn(orr$par); res$fn_first_s <- now() - t0; res$objective_laplace <- v
cat(sprintf("Laplace: build %.1f s, first objective call %.1f s (value %.6f, load %.2f)\n", res$build_laplace_s, res$fn_first_s, v, load1()))
calls <- NULL
for (i in 1:2) { th2 <- orr$par * (1 + 1e-4 * i); t1 <- now(); vi <- orr$fn(th2); tf <- now() - t1; t2 <- now(); gi <- orr$gr(th2); tgr <- now() - t2; calls <- rbind(calls, c(fn = tf, gr = tgr))
  cat(sprintf("Laplace call %d: objective incl. inner solve %.1f s, gradient %.1f s, max|g| %.4g, load %.2f\n", i, tf, tgr, max(abs(gi)), load1())); res[[paste0("grad_", i)]] <- gi }
res$laplace_calls <- calls; res$laplace_fn_median <- median(calls[, "fn"]); res$laplace_gr_median <- median(calls[, "gr"])
full <- orr$env$last.par.best
th_h <- numeric(0); r_ <- orr$env$random
for (i in 1:3) { fl <- full; fl[r_] <- fl[r_] + 1e-6 * i; t1 <- now(); Hr <- orr$env$spHess(fl, random = TRUE); th_h[i] <- now() - t1 }   # a new point each call: the call is cached at an unchanged point
res$inner_hessian_s <- th_h; cat(sprintf("inner Hessian (spHess): first %.1f s, then %.1f s, %.1f s\n", th_h[1], th_h[2], th_h[3]))
res$hwm_laplace_mb <- hwm_mb(); res$rss_end_mb <- rss_mb(); res$load_end <- load1(); cat(sprintf("peak resident set %.0f MB, load %.2f\n", res$hwm_laplace_mb, load1()))
res$tape_laplace <- tape_lines(orr); cat("Laplace tape lines", res$tape_laplace, "\n")
saveRDS(res, file.path(OUT, sprintf("33-timing-%s-%s.rds", DS, LAB)))
