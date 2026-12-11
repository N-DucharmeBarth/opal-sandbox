# Accuracy: (P2) grid and interpolation versus exact fractions;
# (P3) Newton steps versus a converged Baranov solve, Pope pulses versus
# Baranov, snapshot versus catch-weighted compositions. Plain-R runs
# (report = TRUE) plus objective/gradient from the tapes. Writes accuracy.csv.
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1]))), "common.R"))
out <- file.path(here, "accuracy.csv")
rows <- if (file.exists(out) && length(commandArgs(TRUE))) {
  d <- read.csv(out); keep <- !(d$part %in% commandArgs(TRUE)); split(d[keep, ], seq_len(sum(keep)))
} else list()
add <- function(r) { print(r); rows[[length(rows) + 1L]] <<- r
  write.csv(do.call(rbind, rows), out, row.names = FALSE) }
compdiff <- function(a, b) max(abs(unlist(a) - unlist(b[names(a)])))
relmax <- function(a, b) { k <- b != 0; max(abs(a[k] / b[k] - 1)) }
S <- function(...) list(...)
parts <- commandArgs(TRUE); if (!length(parts)) parts <- c("P2", "P3")

if ("P2" %in% parts) for (nm in c("shark", "tuna")) for (fm in c("fixed4", "fixed12", "jitter")) {
  ce <- build_case(S(part = "P2", name = nm, P = 2L, frac_mode = fm, frac_method = "exact"))
  oe <- make_obj(ce$cfg, ce$dat)
  pts <- list(start = oe$par, perturbed = perturb(oe))
  ref <- lapply(pts, function(x) list(fn = oe$fn(x), gr = oe$gr(x),
    rep = run_engine(oe$env$parList(x), ce$dat, ce$cfg, report = TRUE)))
  for (mt in c("grid", "interp")) {
    ca <- build_case(S(part = "P2", name = nm, P = 2L, frac_mode = fm, frac_method = mt), ce$dat)
    oa <- make_obj(ca$cfg, ca$dat)
    for (pt in names(pts)) {
      x <- pts[[pt]]; r0 <- ref[[pt]]
      ra <- run_engine(oa$env$parList(x), ca$dat, ca$cfg, report = TRUE)
      add(data.frame(part = "P2", config = nm, case = paste(fm, mt), ref = "exact",
        point = pt, n_versions = length(ca$cfg$vers), n_versions_ref = length(ce$cfg$vers),
        d_obj = oa$fn(x) - r0$fn, rel_grad = reldiff(oa$gr(x), r0$gr),
        max_comp_absdiff = compdiff(ra$predC, r0$rep$predC),
        max_index_reldiff = relmax(ra$predI, r0$rep$predI),
        max_ssb_reldiff = relmax(ra$ssb, r0$rep$ssb), max_catch_relerr = NA, max_F = NA))
    }
    rm(oa, ca); invisible(gc(FALSE))
  }
}

if ("P3" %in% parts) for (nm in c("shark", "tuna")) for (mult in c(1, 1.5)) {
  P3 <- function(...) modifyList(S(part = "P3", name = nm, P = 2L, comp_type = "catchwt", kprod = "atomic"), S(...))
  cr <- build_case(P3(catch = "baranov", newton_k = 25L))
  dat <- cr$dat; dat$catch <- dat$catch * mult
  or <- make_obj(cr$cfg, dat, runner = run_catch)
  pts <- list(start = or$par, perturbed = perturb(or))
  ref <- lapply(pts, function(x) list(fn = or$fn(x), gr = or$gr(x),
    rep = run_catch(or$env$parList(x), dat, cr$cfg, report = TRUE)))
  rm(or); invisible(gc(FALSE))
  for (pt in names(pts)) add(data.frame(part = "P3", config = nm,
    case = sprintf("baranov k25 (catch x%g)", mult), ref = "itself", point = pt,
    n_versions = 1, n_versions_ref = 1, d_obj = 0, rel_grad = 0, max_comp_absdiff = 0,
    max_index_reldiff = 0, max_ssb_reldiff = 0,
    max_catch_relerr = max(abs(ref[[pt]]$rep$cerr)),
    max_F = max(ref[[pt]]$rep$fmax)))
  cases <- c(lapply(c(2L, 3L, 4L, 6L), function(k) P3(catch = "baranov", newton_k = k)),
             lapply(if (nm == "shark") c(1L, 4L, 12L, 48L) else c(1L, 4L, 12L), function(n) P3(catch = "pope", npulse = n)),
             list(P3(catch = "baranov", newton_k = 25L, comp_type = "snapshot"),
                  P3(catch = "pope", npulse = 1L, comp_type = "snapshot"),
                  P3(catch = "pope", npulse = 4L, comp_type = "snapshot")))
  for (sp in cases) {
    ca <- build_case(sp, dat)
    oa <- make_obj(ca$cfg, dat, runner = run_catch)
    lab <- sprintf("%s %s %s (catch x%g)", sp$catch,
      if (sp$catch == "pope") paste0("n", sp$npulse) else paste0("k", sp$newton_k), sp$comp_type, mult)
    for (pt in names(pts)) {
      x <- pts[[pt]]; r0 <- ref[[pt]]
      ra <- run_catch(oa$env$parList(x), dat, ca$cfg, report = TRUE)
      add(data.frame(part = "P3", config = nm, case = lab, ref = "baranov k25 catchwt",
        point = pt, n_versions = 1, n_versions_ref = 1,
        d_obj = oa$fn(x) - r0$fn, rel_grad = reldiff(oa$gr(x), r0$gr),
        max_comp_absdiff = compdiff(ra$predC, r0$rep$predC),
        max_index_reldiff = relmax(ra$predI, r0$rep$predI),
        max_ssb_reldiff = relmax(ra$ssb, r0$rep$ssb),
        max_catch_relerr = max(abs(ra$cerr)), max_F = max(ra$fmax)))
    }
    rm(oa, ca); invisible(gc(FALSE))
  }
}
