# Equality checks (forms that should agree): objective and gradient,
# relative, at the start values and a perturbed point. Writes equality.csv.
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1]))), "common.R"))
out <- file.path(here, "equality.csv")
secs <- commandArgs(TRUE); if (!length(secs)) secs <- c("K", "M4", "M8", "plain", "P3")
rows <- if (file.exists(out) && length(commandArgs(TRUE))) {
  d <- read.csv(out); split(d, seq_len(nrow(d)))
} else list()
cmp <- function(check, base, alt, drop_par = NULL, points = c("start", "perturbed")) {
  cb <- build_case(base); ca <- build_case(alt, cb$dat)
  ob <- make_obj(cb$cfg, cb$dat, runner = cb$runner)
  oa <- make_obj(ca$cfg, ca$dat, runner = ca$runner)
  keep <- if (is.null(drop_par)) TRUE else !(names(ob$par) %in% drop_par)
  d <- vapply(names(alt), function(k) !identical(alt[[k]], base[[k]]), TRUE)
  for (pt in points) {
    x <- if (pt == "start") ob$par else perturb(ob)
    if (!is.null(drop_par) && pt == "perturbed") x[!keep] <- 0
    fb <- ob$fn(x); fa <- oa$fn(x); gb <- ob$gr(x); ga <- oa$gr(x)
    r <- data.frame(check = check, base = paste(unlist(base), collapse = " "),
      alt = paste(names(alt)[d], unlist(alt[d]), sep = "=", collapse = " "),
      point = pt, objective = fb, rel_obj = abs(fa - fb) / abs(fb),
      rel_grad = reldiff(ga[keep], gb[keep]), finite = is.finite(fa) && all(is.finite(ga)))
    print(r); rows[[length(rows) + 1L]] <<- r
    write.csv(do.call(rbind, rows), out, row.names = FALSE)
  }
  rm(ob, oa); invisible(gc(FALSE))
}
S <- function(...) list(...)
# K: scalar vs atomic age-length-key products
if ("K" %in% secs) for (nm in c("shark", "tuna")) {
  for (fm in c("fixed1", "fixed4", "fixed12")) cmp("K scalar=atomic",
    S(part = "K", name = nm, P = 2L, frac_mode = fm, frac_method = "exact", kprod = "scalar"),
    S(part = "K", name = nm, P = 2L, frac_mode = fm, frac_method = "exact", kprod = "atomic"))
  for (mt in c("exact", "grid", "interp")) cmp("P2 scalar=atomic",
    S(part = "P2", name = nm, P = 2L, frac_mode = "jitter", frac_method = mt, kprod = "scalar"),
    S(part = "P2", name = nm, P = 2L, frac_mode = "jitter", frac_method = mt, kprod = "atomic"))
  # snapping/interpolating an on-grid fraction equals exact
  for (mt in c("grid", "interp")) cmp("P2 on-grid = exact",
    S(part = "P2", name = nm, P = 2L, frac_mode = "fixed1", frac_method = "exact"),
    S(part = "P2", name = nm, P = 2L, frac_mode = "fixed1", frac_method = mt))
}
if ("K" %in% secs) for (mt in c("grid", "interp")) cmp("P2 on-grid = exact",
  S(part = "P2", name = "shark", P = 2L, frac_mode = "fixed12", frac_method = "exact"),
  S(part = "P2", name = "shark", P = 2L, frac_mode = "fixed12", frac_method = mt))
# M: movement forms
for (P in c(4L, 8L)[c("M4", "M8") %in% secs]) {
  base <- S(part = "M", name = "tuna", P = P, move = "scalar")
  for (mv in c("atomic", "dense", "dense_scalar"))
    cmp("M forms agree", base, modifyList(base, list(move = mv)), drop_par = "move_age_slope")
  # age-varying with zero age slope = age-invariant (slope fixed at 0)
  cmp("M age (slope 0) = invariant", base, modifyList(base, list(move = "age_scalar")),
      drop_par = "move_age_slope")
  cmp("M age scalar=atomic", modifyList(base, list(move = "age_scalar")),
      modifyList(base, list(move = "age_atomic")))
}
# plain R (no AD) equals the tape
if ("plain" %in% secs) for (nm in c("shark", "tuna")) {
  cb <- build_case(S(part = "P2", name = nm, P = 2L, frac_mode = "jitter", frac_method = "interp"))
  ob <- make_obj(cb$cfg, cb$dat)
  x <- perturb(ob); pr <- run_engine(ob$env$parList(x), cb$dat, cb$cfg)
  r <- data.frame(check = "plain R = tape", base = paste(nm, "jitter interp"), alt = "plain R",
    point = "perturbed", objective = ob$fn(x), rel_obj = abs(pr - ob$fn(x)) / abs(ob$fn(x)),
    rel_grad = NA, finite = TRUE)
  print(r); rows[[length(rows) + 1L]] <- r
  cc <- build_case(S(part = "P3", name = nm, P = 2L, catch = "baranov", newton_k = 3L))
  oc <- make_obj(cc$cfg, cc$dat, runner = run_catch)
  x <- perturb(oc); pr <- run_catch(oc$env$parList(x), cc$dat, cc$cfg)
  r <- data.frame(check = "plain R = tape", base = paste(nm, "baranov k3"), alt = "plain R",
    point = "perturbed", objective = oc$fn(x), rel_obj = abs(pr - oc$fn(x)) / abs(oc$fn(x)),
    rel_grad = NA, finite = TRUE)
  print(r); rows[[length(rows) + 1L]] <- r
}
write.csv(do.call(rbind, rows), out, row.names = FALSE)
# P3: scalar vs atomic products in the Newton solve and compositions
if ("P3" %in% secs) for (nm in c("shark", "tuna")) for (ct in c("baranov", "pope")) {
  base <- S(part = "P3", name = nm, P = 2L, catch = ct, newton_k = 3L, npulse = 4L, kprod = "scalar")
  cmp("P3 scalar=atomic", base, modifyList(base, list(kprod = "atomic")))
}
write.csv(do.call(rbind, rows), out, row.names = FALSE)
