# Builds output/tables.md from the saved outputs (every number in results.md comes from here or from the named file).
EVD <- "/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation"; O <- file.path(EVD, "output")
f <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = ","); g <- function(x) formatC(x, format = "e", digits = 1)
md <- function(df) { c(paste0("| ", paste(names(df), collapse = " | "), " |"), paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"), apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))) }
out <- character()
# Task 1
S <- read.csv(file.path(O, "t1-summary.csv")); D <- read.csv(file.path(O, "t1-diffs.csv"))
t1 <- data.frame(model = S$model, random = S$n_random, variant = S$variant, done = ifelse(S$finished, "yes", "no (cap)"), iterations = ifelse(is.na(S$iterations), paste0(S$gr_calls, " gr calls"), S$iterations), obj_calls = S$fn_calls, gr_calls = S$gr_calls,
  hessians = ifelse(is.na(S$hessians), "", S$hessians), fit_s = f(S$fit_sec), objective = f(S$objective, 4), load = ifelse(is.na(S$load_end), "run", f(S$load_end, 1)))
out <- c(out, "### Task 1 fits", md(t1), "", "### Task 1 differences (SE units, Schur-complement SE at the reference solution)", md(data.frame(D$model, D$pair, max_diff_SE = f(D$max_diff_se_all, 4), unidentified = D$n_unidentified, at_bound = D$n_at_bound, worst = D$worst_par, objective_diff = g(D$obj_diff))), "")
# Task 4
R <- readRDS(file.path(O, "t4-zero-cells.rds")); t4 <- do.call(rbind, lapply(names(R), function(n) { r <- R[[n]]; data.frame(model = sub("opaka (none)", "opaka (mult)", n, fixed = TRUE), npar = r$npar, tape_before = f(r$ops_before), tape_after = f(r$ops_after), tape_change = paste0(f(100 * (r$ops_after / r$ops_before - 1), 1), "%"), gr_ms_before = f(r$gr_ms_before, 1), gr_ms_after = f(r$gr_ms_after, 1), gr_change = paste0(f(100 * (r$gr_ms_after / r$gr_ms_before - 1), 0), "%"),
  fn_rel_opt = g(r$fn_rel_p), fn_rel_pert = g(r$fn_rel_q), gr_rel_pert = g(r$gr_rel_q), gr_abs_opt = g(r$gr_abs_p)) }))
out <- c(out, "### Task 4", md(t4), "")
# Task 2
A <- readRDS(file.path(O, "t2-partA.rds")); B <- readRDS(file.path(O, "t2-partB.rds")); tr <- A$trace; fn <- tr[tr$kind == "fn", ]; gr <- tr[tr$kind == "gr", ]
t2b <- data.frame(point = c("default start, random effects at 0", "theta*, random effects start at 0 (cold)", "theta*, same call again", "theta*, start at stored conditional modes", "half way default -> theta*, cold"), value = sapply(B[c("def", "star_fresh", "star_warm", "star_modes", "line0.5")], function(z) format(z$value, digits = 10)), seconds = sapply(B[c("def", "star_fresh", "star_warm", "star_modes", "line0.5")], function(z) f(z$sec, 1)))
out <- c(out, "### Task 2 part B", md(t2b), "", sprintf("Part A: %d objective calls (%d NaN), %d gradient calls in %.0f s; value %.2f at the first gradient, %.2f at the last; largest |z| from theta* %.1f -> %.1f; sigma_R %.3f -> %.3f", nrow(fn), sum(!is.finite(fn$value)), nrow(gr), A$sec, gr$value[1], tail(gr$value, 1), gr$maxz[1], tail(gr$maxz, 1), gr$sigma_r[1], tail(gr$sigma_r, 1)), "")
writeLines(out, file.path(O, "tables.md")); cat(out, sep = "\n")
