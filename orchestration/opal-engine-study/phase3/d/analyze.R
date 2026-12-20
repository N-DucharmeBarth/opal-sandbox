# Worker D: compatibility table from the cells (output/cells/*.rds).
#   Rscript --no-init-file analyze.R  -> output/matrix.csv, output/gains.csv, printed summary
# Reference of a cell: the same model, state, likelihood (lf) and selectivity with catch = pope, lik = plain,
# dyn = walk (K proved walk = dev loop). Exact: objective and gradient within 1e-10 relative of the reference
# (estimation and full purpose). Gains (joint tape lines): effect of option o = tape(cell) / tape(cell without o) - 1;
# kept if no more than 20 % of |effect alone| (reference + o) worse, or 1 % of the tape when the effect alone is below 5 %.
D <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d"
fs <- list.files(file.path(D, "output", "cells"), pattern = "\\.rds$", full.names = TRUE); fs <- fs[file.size(fs) > 0]   # zero-size: placeholders of cells not run
cells <- lapply(fs, readRDS)
key <- function(r) {
  o <- strsplit(as.character(r$options), ";")[[1]]; kv <- setNames(sub(".*=", "", o), sub("=.*", "", o))
  list(model = as.character(r$model), state = as.character(r$state), lf = as.integer(r$lf), sel = as.integer(r$selstep),
       catch = kv[["catch"]], lik = kv[["lik"]], dyn = kv[["dyn"]])
}
K <- do.call(rbind, lapply(cells, function(x) as.data.frame(key(x$row))))
K$id <- seq_len(nrow(K))
find <- function(k, ...) {
  m <- modifyList(as.list(k), list(...))
  i <- which(K$model == m$model & K$state == m$state & K$lf == m$lf & K$sel == m$sel & K$catch == m$catch &
             K$lik == m$lik & K$dyn == m$dyn)
  if (length(i)) i[1] else NA
}
rel <- function(a, b) abs(a - b) / max(abs(b), 1e-300)
grel <- function(a, b) if (length(a) != length(b)) NA else max(abs(a - b)) / max(1, max(abs(b)))
num <- function(x) suppressWarnings(as.numeric(as.character(x)))
rows <- list(); gains <- list()
for (i in seq_len(nrow(K))) {
  k <- K[i, ]; x <- cells[[i]]; r <- x$row
  j <- find(k, catch = "pope", lik = "plain", dyn = "walk")
  ref <- if (is.na(j)) NULL else cells[[j]]
  ex_fn <- if (is.null(ref)) NA else rel(x$fn, ref$fn); ex_gr <- if (is.null(ref)) NA else grel(x$gr, ref$gr)
  exf_fn <- if (is.null(ref)) NA else rel(x$fn_full, ref$fn_full); exf_gr <- if (is.null(ref)) NA else grel(x$gr_full, ref$gr_full)
  tape <- num(r$tape_est); tape_ref <- if (is.null(ref)) NA else num(ref$row$tape_est)
  # gains of each option in this cell vs alone
  opts <- list(cap = list(catch = "pope"), lean_lik = list(lik = "plain"), dyn = list(dyn = "walk"))
  gk <- c()
  for (o in names(opts)) {
    if (k[[names(opts[[o]])]] == opts[[o]][[1]]) next
    jw <- do.call(find, c(list(k), opts[[o]]))          # cell without o
    if (is.na(jw)) next
    alone <- list(catch = "pope", lik = "plain", dyn = "walk"); alone[[names(opts[[o]])]] <- k[[names(opts[[o]])]]
    ja <- do.call(find, c(list(k), alone)); if (is.na(ja) || is.na(j)) next
    e_comb <- tape / num(cells[[jw]]$row$tape_est) - 1
    e_alone <- num(cells[[ja]]$row$tape_est) / tape_ref - 1
    # one-sided: a gain (negative effect) or a cost (positive effect) is kept if the combination is no more than
    # 20 % of |effect alone| worse (a larger gain or a smaller cost in combination is kept, flagged "better")
    kept <- (e_comb - e_alone) <= max(0.2 * abs(e_alone), 0.01)
    lab <- if (o == "dyn") paste0("dyn_", k$dyn) else o
    gk <- c(gk, sprintf("%s %+.1f%% (alone %+.1f%%)%s", lab, 100 * e_comb, 100 * e_alone, if (!kept) " NOT KEPT" else if (e_comb < e_alone - max(0.2 * abs(e_alone), 0.01)) " better" else ""))
    gains[[length(gains) + 1]] <- data.frame(model = k$model, state = k$state, lf = k$lf, sel = k$sel, catch = k$catch,
      lik = k$lik, dyn = k$dyn, option = lab, effect_comb = e_comb, effect_alone = e_alone, kept = kept)
  }
  sparse <- if (!is.null(r$inner_nnz)) {
    nn <- num(r$inner_nnz); nr <- if (is.null(ref) || is.null(ref$row$inner_nnz)) NA else num(ref$row$inner_nnz)
    sprintf("nnz %s (ref %s), nnz(L) %s", nn, nr, num(r$nnz_L))
  } else ""
  cap <- if (k$catch != "pope") sprintf("%s, h %.4f", if (isTRUE(as.logical(r$inf_fn_finite)) && num(r$inf_gr_nonfinite) == 0) "finite" else "NOT FINITE", num(r$inf_max_h))
         else sprintf("pope: fn %s, %s non-finite gr", format(num(r$inf_fn), digits = 3), r$inf_gr_nonfinite)
  rows[[i]] <- data.frame(model = k$model, state = k$state, lf = c("multinom", "", "DM")[k$lf], sel = c("const", "step")[k$sel + 1],
    catch = k$catch, lik = k$lik, dyn = k$dyn,
    builds = isTRUE(is.finite(x$fn)) && isTRUE(as.logical(r$gr_finite)) && isTRUE(is.finite(x$fn_full)) && isTRUE(as.logical(r$gr_full_finite)),
    simulate = as.character(r$simulate_ok), ex_fn = ex_fn, ex_gr = ex_gr, exfull_fn = exf_fn, exfull_gr = exf_gr,
    tape = tape, tape_ratio = tape / tape_ref, grad_s = num(r$grad_s), load = num(r$grad_load),
    sparse = sparse, cap = cap, gains = paste(gk, collapse = "; "))
}
tab <- do.call(rbind, rows)
tab$exact <- with(tab, ifelse(is.na(ex_fn), NA, ex_fn <= 1e-10 & ex_gr <= 1e-10 & exfull_fn <= 1e-10 & exfull_gr <= 1e-10))
tab <- tab[order(tab$model, tab$state, tab$lf, tab$sel, tab$catch, tab$lik, tab$dyn), ]
utils::write.csv(tab, file.path(D, "output", "matrix.csv"), row.names = FALSE)
G <- do.call(rbind, gains); utils::write.csv(G, file.path(D, "output", "gains.csv"), row.names = FALSE)
options(width = 250)
print(tab[, c("model", "state", "lf", "sel", "catch", "lik", "dyn", "builds", "exact", "ex_fn", "ex_gr", "exfull_gr", "tape", "tape_ratio", "sparse", "cap")], row.names = FALSE)
cat("\nnot kept:\n"); print(G[!G$kept, ], row.names = FALSE)
cat(sprintf("\ncells %d, builds %d, exact %d/%d\n", nrow(tab), sum(tab$builds), sum(tab$exact, na.rm = TRUE), sum(!is.na(tab$exact))))
