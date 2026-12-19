# P3b: operator histogram of the joint tape (which TMBad operators make up the lines), full and by component
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
DS <- Sys.getenv("DATASET", "wcpo"); LABEL <- Sys.getenv("P3_LABEL", "base")
if (DS == "ioyft") { D0 <- io_yft_data; P0 <- io_yft_parameters; M0 <- io_yft_map }
p3_set_fixed(P0, M0)
ops <- function(data) { obj <- RTMB::MakeADFun(func = cmb(opal_model, data), parameters = P0, map = M0, silent = TRUE)
  tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); l <- readLines(tf); unlink(tf)
  l <- l[-1]; if (length(l) < 5) stop("unexpected"); op <- sub("^\\s+", "", l); op <- sub("\\s.*$", "", op); isnum <- grepl("^[-+0-9.eE]+$", op); op <- sub("(Op|matmul)[0-9]+$", "\\1", op); op[isnum] <- NA; op <- op[cumsum(!is.na(op)) > 0]; k <- cumsum(!is.na(op)); op <- op[!is.na(op)][k]  # continuation lines of multi-output ops are counted under their op
  list(head = head(l, 12), tab = sort(table(op), decreasing = TRUE)) }
sw <- function(d, cpue = TRUE, lf = TRUE, wf = TRUE) { if (!cpue) d$cpue_switch <- 0L; if (!lf) d$lf_switch <- 0L; if (!wf) d$wf_switch <- 0L; d }
b <- ops(sw(D0, FALSE, FALSE, FALSE)); c1 <- b; d <- ops(sw(D0, FALSE, FALSE, TRUE))
print(b$head[1:3]); cat("DYN\n"); print(head(b$tab, 15)); cat("LF-only increment (LF minus dyn)\n")
df <- function(x, y) { n <- union(names(x), names(y)); r <- setNames(as.numeric(x[n]) , n); r[is.na(r)] <- 0; y2 <- setNames(as.numeric(y[n]), n); y2[is.na(y2)] <- 0; sort(r - y2, decreasing = TRUE) }
cat("LF increment\n"); print(head(df(c1$tab, b$tab), 12)); cat("WF increment\n"); print(head(df(d$tab, b$tab), 12))
saveRDS(list(dyn = b$tab, lf = c1$tab, wf = d$tab), file.path(OUT, sprintf("32-tape-ops-%s-%s.rds", DS, LABEL)))
