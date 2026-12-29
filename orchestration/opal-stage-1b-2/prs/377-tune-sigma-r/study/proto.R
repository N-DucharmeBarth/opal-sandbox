# Prototype on the study's own tape: Rscript proto.R <from> <to> <worker> <workers>, in the folder of the
# study (lib.R) with solver.R beside it; results go to $STUDY_OUT.
source("lib.R"); source("solver.R")
a <- as.integer(commandArgs(TRUE)); out <- Sys.getenv("STUDY_OUT")
jobs <- expand.grid(info = c(1, .1), sigma = c(.3, .6, .9), rep = a[1]:a[2]); jobs <- jobs[seq_len(nrow(jobs)) %% a[4] == a[3] %% a[4], ]
m <- load_opaka(); osim <- make_obj(m, m$data, m$par); ti <- tape_info(m, osim); nd <- length(ti$dev)
st <- m$par; st$rdev_y[] <- 0; st$init_rdev_a[] <- 0; lim <- log(c(.05, 3))
shift <- function(v, b, x) { v[ti$dev] <- v[ti$dev] + (b * exp(2 * x) - v[ti$isb] * exp(2 * v[ti$js])) / 2; v }
make_eval <- function(obj, method) function(x, f) { b <- b_mt(f, ti)
  g <- fit_pen(obj, ti, shift(f$par, b, x), b, sigma = exp(x)); if (!g$ok) return(list(ok = FALSE))
  b1 <- b_mt(g, ti); v <- g$par[ti$dev]
  r <- if (method == "update") log(sqrt(var(v) + mean(g$se[ti$dev]^2))) - x else {
    sl <- as.vector(obj$gr(g$par))[ti$js] - (nd - sum(b1)); .5 * log(max(1 - sl / nd, .25)) }
  list(ok = TRUE, r = r, db = max(abs(b1 - b)), state = g) }
for (i in seq_len(nrow(jobs))) { j <- jobs[i, ]; file <- file.path(out, sprintf("s%g_i%g_r%03d.rds", j$sigma, j$info, j$rep)); if (file.exists(file)) next
  s <- simulate_rep(m, osim, j$sigma, j$info, seed = 1e5 * j$sigma * 10 + j$rep); obj <- make_obj(m, s$data, m$par)
  f0 <- fit_pen(obj, ti, full_par(m, obj, st), rep(1, nd), sigma = .6); res <- list()
  for (me in c("update", "ss3")) for (se in c(TRUE, FALSE)) { t <- system.time(z <- tryCatch(search_sigma(make_eval(obj, me), log(.6), f0, lim, secant = se), error = function(e) list(why = conditionMessage(e), sigma = NA, last = NA, n = NA)))[3]
    z$state <- NULL; res[[paste(me, if (se) "secant" else "plain")]] <- c(z, sec = unname(t)) }
  saveRDS(c(j, list(res = res)), file); cat(basename(file), sapply(res, function(z) paste(z$why, signif(z$last, 3), z$n)), "\n", sep = " | ") }
