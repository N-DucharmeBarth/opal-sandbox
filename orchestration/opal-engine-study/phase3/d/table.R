# Worker D: the compatibility table in Markdown (output/matrix.md) from output/matrix.csv and output/gains.csv
# (run analyze.R first). One row per cell; verdict rules in results.md.
D <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d/output"
T <- read.csv(file.path(D, "matrix.csv")); G <- read.csv(file.path(D, "gains.csv"))
fmt <- function(x) ifelse(is.na(x), "", ifelse(x == 0, "0", sprintf("%.0e", x)))
# lines each module adds to opal (git diff --numstat d2306d9..a4d9737, R/ only; + = added, - = removed)
mod_lines <- c(A = "A +189/-8 (state; D1, D5 +11/-2)", B = "B ~20 of +155/-5 (scalar cap, e)", C = "C +133/-3 (lik forms)",
               Csel = "C +20/-1 (per-step sel)", E = "E +258 (ops; D2-D4 +20/-5)", K = "K lean walk (base)")
rows <- lapply(seq_len(nrow(T)), function(i) {
  r <- T[i, ]
  g <- G[G$model == r$model & G$state == r$state & G$lf == c(multinom = 1, DM = 3)[r$lf] & G$sel == (r$sel == "step") &
         G$catch == r$catch & G$lik == r$lik & G$dyn == r$dyn, ]
  worse <- g[!g$kept, ]
  better <- g[g$kept & g$effect_comb < g$effect_alone - pmax(0.2 * abs(g$effect_alone), 0.01), ]
  gains <- if (!nrow(g)) "(reference)" else paste0(
    paste(sprintf("%s %+.0f%%%s", g$option, 100 * g$effect_comb,
                  ifelse(!g$kept, sprintf(" (alone %+.0f%%)", 100 * g$effect_alone), "")), collapse = ", "))
  mods <- c(if (r$state == "random") mod_lines["A"], if (r$catch != "pope") mod_lines["B"],
            if (r$lik == "lean" && r$lf == "DM") mod_lines["C"], if (r$sel == "step") mod_lines["Csel"],
            if (r$dyn == "ops") mod_lines["E"], if (r$dyn == "lean") mod_lines["K"])
  read <- if (!length(mods)) "dev forms (walk = loop)" else paste(mods, collapse = "; ")
  sparse <- if (nzchar(r$sparse)) sub("nnz (\\d+) \\(ref (\\d+)\\), nnz\\(L\\) (\\d+)", "\\1 / ref \\2 / L \\3", r$sparse) else ""
  cap <- if (r$catch == "pope") "" else sub("finite, h ", "finite, max h ", r$cap)
  caveat <- character()
  if (nrow(worse)) caveat <- c(caveat, sprintf("%s cost %+.0f%% vs %+.0f%% alone (same absolute lines; base smaller)", worse$option, 100 * worse$effect_comb, 100 * worse$effect_alone))
  if (r$catch != "pope" && r$sel == "step" && r$dyn != "walk") caveat <- c(caveat, "cap's max_a sel per step: +15-17% tape with per-step sel")
  if (r$lf == "DM" && r$lik == "lean") caveat <- c(caveat, "DM lean = DM plain tape (C: no gain)")
  ok <- isTRUE(r$builds) && isTRUE(r$exact) && (r$state != "random" || grepl("^(\\d+) / ref \\1", sparse))
  verdict <- if (!ok) "conflicts" else if (length(caveat)) "works with caveat" else "works"
  data.frame(model = r$model, state = substr(r$state, 1, 3), lik = r$lf, sel = r$sel, catch = sub("pope_cap_", "", r$catch),
             form = r$lik, dyn = r$dyn, builds = ifelse(r$builds, "yes", "NO"),
             exact = sprintf("%s / %s", fmt(max(r$ex_fn, r$ex_gr)), fmt(max(r$exfull_fn, r$exfull_gr))),
             tape = sprintf("%.0fk (%.2f)", r$tape / 1000, r$tape_ratio), sparse = sparse, gains = gains, cap = cap,
             readability = read, verdict = verdict, reason = if (length(caveat)) paste(caveat, collapse = "; ") else "")
})
M <- do.call(rbind, rows)
hdr <- c("model", "state", "lik", "sel", "catch", "form", "dyn", "builds (both purposes)", "exact: estimation / full (max rel.)",
         "joint tape (ratio to ref.)", "sparse: nnz / ref / nnz(L)", "gains: option effect in the cell", "cap at infeasible point",
         "readability (modules, lines)", "verdict", "reason")
out <- c(paste0("| ", paste(hdr, collapse = " | "), " |"), paste0("|", paste(rep("---", length(hdr)), collapse = "|"), "|"),
         apply(M, 1, function(z) paste0("| ", paste(z, collapse = " | "), " |")))
writeLines(out, file.path(D, "matrix.md"))
print(table(M$model, M$verdict))
