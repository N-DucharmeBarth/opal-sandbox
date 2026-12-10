# Summary tables for report.md from results.csv.
# Usage: Rscript --no-init-file summarise.R
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
r <- read.csv(file.path(here, "results.csv"))
r$case <- paste(r$config, r$P)
fmt <- function(x, d = 1) formatC(x, format = "f", digits = d)
md <- function(d) {
  cat("|", paste(names(d), collapse = " | "), "|\n|", paste(rep("---", ncol(d)), collapse = " | "), "|\n")
  for (i in seq_len(nrow(d))) cat("|", paste(d[i, ], collapse = " | "), "|\n")
  cat("\n")
}
get <- function(cs, fm, v, col) r[r$case == cs & r$form == fm & r$variant == v, col]
cat("## Main table (S0)\n\n")
s0 <- r[r$variant == "S0", ]
md(data.frame(config = s0$config, P = s0$P, form = s0$form, build_s = fmt(s0$build_s, 2),
              fn_ms = fmt(s0$fn_ms), gr_ms = fmt(s0$gr_ms), tape_ops_M = fmt(s0$tape_opstack / 1e6, 2),
              peak_rss_MB = fmt(s0$peak_rss_mb, 0)))
cat("## Axis overhead, 1 partition (ratio to A)\n\n")
o <- do.call(rbind, lapply(c("shark 1", "tuna 1"), function(cs) do.call(rbind, lapply(c("F", "D"), function(fm)
  data.frame(case = cs, form = fm,
    build = fmt(get(cs, fm, "S0", "build_s") / get(cs, "A", "S0", "build_s"), 3),
    fn = fmt(get(cs, fm, "S0", "fn_ms") / get(cs, "A", "S0", "fn_ms"), 3),
    gr = fmt(get(cs, fm, "S0", "gr_ms") / get(cs, "A", "S0", "gr_ms"), 3),
    tape = fmt(get(cs, fm, "S0", "tape_opstack") / get(cs, "A", "S0", "tape_opstack"), 3))))))
md(o)
cat("## F vs D (ratio D/F)\n\n")
cs <- unique(r$case)
md(do.call(rbind, lapply(cs, function(c) data.frame(case = c,
  build = fmt(get(c, "D", "S0", "build_s") / get(c, "F", "S0", "build_s"), 3),
  fn = fmt(get(c, "D", "S0", "fn_ms") / get(c, "F", "S0", "fn_ms"), 3),
  gr = fmt(get(c, "D", "S0", "gr_ms") / get(c, "F", "S0", "gr_ms"), 3),
  tape = fmt(get(c, "D", "S0", "tape_opstack") / get(c, "F", "S0", "tape_opstack"), 3)))))
cat("## Time in state (S1, S2 relative to S0)\n\n")
tis <- r[r$form %in% c("A", "F"), ]
md(do.call(rbind, lapply(seq_len(nrow(tis)), function(i) { x <- tis[i, ]
  b <- tis[tis$case == x$case & tis$form == x$form & tis$variant == "S0", ]
  data.frame(case = x$case, form = x$form, variant = x$variant, build_s = fmt(x$build_s, 2),
    build_ratio = fmt(x$build_s / b$build_s, 3), fn_ms = fmt(x$fn_ms), gr_ms = fmt(x$gr_ms),
    tape_ratio = fmt(x$tape_opstack / b$tape_opstack, 3), peak_rss_MB = fmt(x$peak_rss_mb, 0),
    history_on_request_ms = ifelse(is.na(x$history_on_request_ms), "", fmt(x$history_on_request_ms, 0)))
})))
