# P3b step 1: tape profile by component. Joint (penalised) objective, MakeADFun with opal_baseline_map, compression irrelevant (tape size only).
# TAPE_LIB (default /home/user/p3-lib) selects the engine build; DATASET = wcpo | ioyft.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
DS <- Sys.getenv("DATASET", "wcpo"); LABEL <- Sys.getenv("P3_LABEL", "base")
if (DS == "ioyft") { D0 <- io_yft_data; P0 <- io_yft_parameters; M0 <- io_yft_map }
p3_set_fixed(P0, M0)
cat(sprintf("dataset %s label %s load %.2f\n", DS, LABEL, load1()))
tl <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
prof <- function(label, data) {
  t0 <- now(); obj <- RTMB::MakeADFun(func = cmb(opal_model, data), parameters = P0, map = M0, silent = TRUE); tb <- now() - t0
  n <- tl(obj); f <- obj$fn(obj$par); cat(sprintf("%-28s tape %8d lines  build %.1f s  objective %.9g  load %.2f\n", label, n, tb, f, load1())); flush.console()
  data.frame(variant = label, tape_lines = n, build_s = tb, objective = f) }
res <- list(); sw <- function(d, cpue = TRUE, lf = TRUE, wf = TRUE) { if (!cpue) d$cpue_switch <- 0L; if (!lf) d$lf_switch <- 0L; if (!wf) d$wf_switch <- 0L; d }
res$full  <- prof("full", D0)
if (identical(Sys.getenv("P3_FULLONLY"), "1")) { out <- do.call(rbind, res); saveRDS(out, file.path(OUT, sprintf("32-tape-profile-%s-%s.rds", DS, LABEL))); quit(save = "no") }
res$dyn   <- prof("dynamics only", sw(D0, FALSE, FALSE, FALSE))
res$cpue  <- prof("dynamics + cpue", sw(D0, TRUE, FALSE, FALSE))
res$lf    <- prof("dynamics + length comp", sw(D0, FALSE, TRUE, FALSE))
res$wf    <- prof("dynamics + weight comp", sw(D0, FALSE, FALSE, TRUE))
# growth + pla + selectivity chain alone
f_sel <- function(p) { getAll(D0, p, warn = FALSE)
  mu_a <- get_growth(n_age, A1, A2, exp(log_L1), exp(log_L2), log_k); sd_a <- get_sd_at_age(mu_a, exp(log_L1), exp(log_L2), log_CV1, log_CV2)
  pla <- get_pla(len_lower, len_upper, mu_a, sd_a); sel <- get_selectivity(D0, par_sel, pla, len_mid, age_a = seq(1, by = 1, length.out = n_age)); sum(sel) }
environment(f_sel) <- asNamespace("opal"); f_sel <- local({ g <- f_sel; environment(g) <- new.env(parent = asNamespace("opal")); g })
t0 <- now(); os <- RTMB::MakeADFun(f_sel, P0, map = M0, silent = TRUE); res$sel <- data.frame(variant = "growth + PLA + selectivity", tape_lines = tl(os), build_s = now() - t0, objective = os$fn(os$par))
cat(sprintf("%-28s tape %8d lines\n", "growth + PLA + selectivity", res$sel$tape_lines))
out <- do.call(rbind, res); print(out); saveRDS(out, file.path(OUT, sprintf("32-tape-profile-%s-%s.rds", DS, LABEL)))
