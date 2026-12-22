# Shared by the scripts: load the engine, build a case from key=value specs.
here <- dirname(normalizePath(sys.frame(1)$ofile))   # this file's folder
source(file.path(here, "engine.R"))

# spec: list(part, name, P, ...); returns cfg, dat, runner
build_case <- function(spec, dat = NULL) {
  if (spec$part == "P3") {
    cfg <- make_catch_config(spec$name, spec$P, spec$catch, spec$npulse %||% 1L,
                             spec$newton_k %||% 3L, spec$comp_type %||% "catchwt",
                             spec$kprod %||% "scalar")
    if (is.null(dat)) dat <- make_catch_data(cfg)
    list(cfg = cfg, dat = dat, runner = run_catch)
  } else {
    cfg <- make_config(spec$name, spec$P, spec$frac_mode %||% "fixed1",
                       spec$frac_method %||% "exact", spec$kprod %||% "scalar",
                       spec$move)
    if (is.null(dat)) dat <- make_data(cfg)
    list(cfg = cfg, dat = dat, runner = run_engine)
  }
}
`%||%` <- function(a, b) if (is.null(a)) b else a
parse_spec <- function(args) {
  kv <- strsplit(args, "=", fixed = TRUE)
  s <- setNames(lapply(kv, `[`, 2), vapply(kv, `[`, "", 1))
  for (k in c("P", "npulse", "newton_k")) if (!is.null(s[[k]])) s[[k]] <- as.integer(s[[k]])
  s
}
perturb <- function(obj, sd = 0.02, seed = 11L) {
  set.seed(seed); obj$par + rnorm(length(obj$par), 0, sd)
}
reldiff <- function(a, b) max(abs(a - b)) / max(abs(b), 1e-300)
