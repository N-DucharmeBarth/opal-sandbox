# Part 1, Opakapaka. Rscript run-opaka.R <reps from> <to> <worker> <workers> [sigmas] [infos]
# One file per replicate in $STUDY_OUT, so a stopped run continues.
source("lib.R")
arg <- commandArgs(TRUE); reps <- as.integer(arg[1]):as.integer(arg[2]); wk <- as.integer(arg[3]); nw <- as.integer(arg[4])
num <- function(i, d) if (length(arg) >= i) as.numeric(strsplit(arg[i], ",")[[1]]) else d
out <- Sys.getenv("STUDY_OUT", "/home/user/runs/opaka"); dir.create(out, FALSE, TRUE)
jobs <- expand.grid(sigma = num(5, c(.3, .6, .9)), info = num(6, c(1, .1)), rep = reps)
jobs <- jobs[seq_len(nrow(jobs)) %% nw == wk %% nw, ]
m <- load_opaka(); osim <- make_obj(m, m$data, m$par); ti <- tape_info(m, osim); dg <- make_depl(m)
nd <- length(ti$dev); st <- m$par; st$rdev_y[] <- 0; st$init_rdev_a[] <- 0

one <- function(sigma, info, rep) {
  s <- simulate_rep(m, osim, sigma, info, seed = 1e5 * sigma * 10 + rep)
  obj <- make_obj(m, s$data, m$par); x0 <- full_par(m, obj, s$par); tq <- quantities(obj, x0, s$data)
  row <- function(method, f, q, se, sec) data.frame(sigma_true = sigma, info = info, rep = rep, method = method,
    sigma = f$sigma, B0 = q[["B0"]], depl = q[["depl"]], msy = q[["msy"]], se_ls = se[1], se_lB0 = se[2], se_ld = se[3],
    ok = f$ok, at_low = f$at_low, settled = f$settled %||% NA, why = f$why %||% "", n01 = f$n01 %||% NA,
    n_refits = f$n_refits %||% 0, sigma_1 = if (is.null(f$path)) NA else f$path[2], sumb = f$sumb %||% NA, pen = q[["pen"]],
    alt = f$alt %||% NA, from_F = f$from_F %||% NA, nshift = f$nshift %||% 0, sec = sec, B0_true = tq[["B0"]], depl_true = tq[["depl"]], msy_true = tq[["msy"]],
    sd_dev = sd(x0[ti$dev]), infeasible = s$infeasible, row.names = NULL)
  none <- c(B0 = NA, depl = NA, msy = NA, pen = NA)
  pen <- function(method, expr) { t <- system.time(f <- tryCatch(expr, error = function(e) e))[3]
    if (inherits(f, "error")) return(row(method, list(sigma = NA, ok = FALSE, at_low = NA, settled = FALSE,
      why = paste("error:", conditionMessage(f))), none, rep(NA, 3), t))
    if (is.null(f$V)) return(row(method, f, none, rep(NA, 3), t))
    j <- which(ti$nm == "log_B0")
    row(method, f, quantities(obj, f$par, s$data), c(if (method %in% c("D", "F", "G")) NA else f$se[ti$js], f$se[j], se_ldepl(dg, f)), t) }
  f0 <- fit_pen(obj, ti, full_par(m, obj, st), rep(1, nd), sigma = 0.6)  # common start: sigma_R fixed at 0.6
  fF <- NULL
  r <- list(pen("F", fF <- iterate("F", obj, ti, f0)))
  # A: when it collapses, `alt` is what it gives when started from F.
  r <- c(r, list(pen("A", { f <- fit_pen(obj, ti, f0$par, rep(1, nd)); if (f$at_low || !f$ok) f$alt <- fit_pen(obj, ti, fF$par, rep(1, nd))$sigma; f })))
  # B and C without an answer: `from_F` is what they give when started at F's
  # answer and its b (0.02 or so: collapsed, -1: not settled). A diagnostic only.
  retry <- function(f, type) { if (isTRUE(f$settled) && f$sigma >= .05) return(f)
    g <- tryCatch(iterate(type, obj, ti, fF), error = function(e) NULL)
    f$from_F <- if (is.null(g)) NA else if (g$settled || g$at_low) g$sigma else -1; f }
  r <- c(r, list(pen("B", retry(iterate("B", obj, ti, f0), "B"))))
  # C: `alt` is the answer from another start (sigma_R fixed at 0.2 first), for the first 30.
  r <- c(r, list(pen("C", { f <- iterate("C", obj, ti, f0)
    if (rep <= 30) { g <- iterate("C", obj, ti, fit_pen(obj, ti, f0$par, rep(1, nd), sigma = .2)); f$alt <- if (g$settled) g$sigma else -1 }
    retry(f, "C") })))
  r <- c(r, list(pen("D", iterate("D", obj, ti, f0, sigma))))
  r <- c(r, list(pen("G", iterate("D", obj, ti, f0, 0.6))))              # fixed at 0.6, true or not
  t <- system.time(e <- tryCatch(fit_laplace(m, s$data, par_list(m, ti, f0$par)), error = function(e) e))[3]
  if (!inherits(e, "error")) r <- c(r, list(row("E", e, as.list(e$q), c(e$se_ls, e$se_lB0, e$se_ld), t)))
  else r <- c(r, list(row("E", list(sigma = NA, ok = FALSE, at_low = NA, why = paste("error:", conditionMessage(e))), none, rep(NA, 3), t)))
  do.call(rbind, r)
}
for (i in seq_len(nrow(jobs))) { j <- jobs[i, ]
  file <- file.path(out, sprintf("s%g_i%g_r%04d.csv", j$sigma, j$info, j$rep)); if (file.exists(file)) next
  t0 <- Sys.time(); x <- tryCatch(one(j$sigma, j$info, j$rep), error = function(e) { cat(basename(file), "error", conditionMessage(e), "\n"); NULL })
  if (!is.null(x)) { write.csv(x, paste0(file, ".tmp"), row.names = FALSE); file.rename(paste0(file, ".tmp"), file) }
  cat(basename(file), round(as.numeric(Sys.time() - t0, units = "secs")), "s\n"); gc(FALSE)
}
