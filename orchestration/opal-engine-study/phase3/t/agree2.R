T_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t"
ld <- function(l) readRDS(file.path(T_DIR, "output", sprintf("fit-%s.rds", l)))
pairs <- list(c("ioyft-lap-def-dev","ioyft-lap-def-rec"), c("ioyft-lap-fast-dev","ioyft-lap-fast-rec"), c("ioyft-lap-def-dev","ioyft-lap-fast-rec"), c("ioyft-lap-def-rec","ioyft-lap-fast-rec"),
  c("ioyft-pen-dev","ioyft-pen-rec"), c("ioyft-step-fast-walk","ioyft-step-fast-rec"),
  c("wcpo-lap-def-dev","wcpo-lap-def-rec"), c("wcpo-lap-fast-dev","wcpo-lap-fast-rec"), c("wcpo-lap-def-dev","wcpo-lap-fast-rec"), c("wcpo-lap-def-rec","wcpo-lap-fast-rec"), c("wcpo-pen-dev","wcpo-pen-rec"))
out <- do.call(rbind, lapply(pairs, function(p) { a <- ld(p[1]); b <- ld(p[2]); x <- a$par; y <- b$par
  d <- abs(x - y); rel <- d / pmax(abs(y), 1); i <- which.max(rel)
  data.frame(a = p[1], b = p[2], d_obj = a$res$final_objective - b$res$final_objective, max_abs = max(d), max_rel_floor1 = max(rel), worst = sprintf("%s[%d]", names(x)[i], sum(names(x)[1:i] == names(x)[i])), worst_a = x[i], worst_b = y[i], n_gt_1e4 = sum(rel > 1e-4)) }))
print(out, digits = 4, row.names = FALSE); write.csv(out, file.path(T_DIR, "output", "agreement-pairs.csv"), row.names = FALSE)
