# Bins design note (#241/#243), prototype 1: the mapping rule.
#
# Rebuilds each composition sample's mapping matrix (observed bins x model
# length bins) from long-table edges plus the likelihood rows (min_size,
# max_size, tails) with ONE rule for every sample, and compares it with the
# lf_rebin_s / lf_scheme_edges that 0.2.0's prep_lf_data() stored in the
# bundled data. Also counts distinct matrices per dataset.
#
# Run: Rscript --no-init-file mapping.R   (opal 1295532 or later installed)
# Output: mapping.csv (one row per dataset and composition type)

suppressPackageStartupMessages(library(opal))
here <- tryCatch(dirname(normalizePath(sys.frame(1)$ofile)), error = function(e) ".")

# --- The proposed rule --------------------------------------------------------
# edges: a sample's bin edges in model units (after .opal_unit_convert)
# grid:  model length edges (length_bin_start + 0:count * width)
# min_size, max_size: likelihood row values (lower edges of the first and last
#   model bins kept; NA = grid ends)
# tails: "accumulate" or "truncate"
# src:   source edges the prediction lives on (grid for length; lw_a * grid^lw_b
#   for weight compositions)
map_sample <- function(edges, grid, min_size = NA, max_size = NA,
                       tails = "accumulate", tol = 1e-8 * min(diff(grid)),
                       src = grid, snap = TRUE) {
  # 1. snap edges within tol of a source edge (length samples only)
  if (snap) {
    near <- vapply(edges, function(e) src[which.min(abs(src - e))], 0)
    hit <- abs(edges - near) <= tol
    edges[hit] <- near[hit]
  } else hit <- rep(FALSE, length(edges))
  aligned <- all(hit)
  # 2. tail pooling of the observed bins at min_size / max_size: bins whose
  #    upper edge is <= min_size join the next bin; bins whose lower edge is
  #    > max_size join the previous one (0.2.0's minbin/maxbin for samples on
  #    the model grid; the same rule for any other sample)
  lo <- 1L; hi <- length(edges) - 1L
  if (!is.na(min_size)) while (lo < hi && edges[lo + 1L] <= min_size + tol) lo <- lo + 1L
  if (!is.na(max_size)) while (hi > lo && edges[hi] > max_size + tol) hi <- hi - 1L
  pooled <- edges[lo:(hi + 1L)]
  # 3. prediction edges: accumulate stretches the outer bins to the source ends
  pe <- pooled
  if (tails == "accumulate") {
    pe[1L] <- min(pe[1L], src[1L])
    pe[length(pe)] <- max(pe[length(pe)], src[length(src)])
  }
  list(edges = pooled, lo = lo, hi = hi, aligned = aligned,
       matrix = rebin_matrix(src, pe))
}

# Observed counts pooled the same way
pool_counts <- function(x, lo, hi) {
  if (lo > 1L) x[lo] <- sum(x[seq_len(lo)])
  if (hi < length(x)) x[hi] <- sum(x[hi:length(x)])
  x[lo:hi]
}

# --- Compare with 0.2.0 on the bundled data ----------------------------------
compare_lf <- function(name, d) {
  if (is.null(d$lf_rebin_s) || is.null(d$lf_scheme)) {
    return(data.frame(dataset = name, type = "length", n_obs = d$n_lf %||% 0L,
                      note = "no lf schemes stored"))
  }
  grid <- d$len_bin_start + (0:d$n_len) * d$len_bin_width
  tol <- d$lf_edge_tol %||% (1e-8 * d$len_bin_width)
  tails <- d$lf_tails %||% "accumulate"
  flat_fishery <- unlist(lapply(seq_along(d$lf_fishery_f), function(j)
    rep(d$lf_fishery_f[j], d$lf_n_f[j])))
  max_m <- max_e <- 0
  keys <- character()
  pairs <- character()
  for (i in seq_along(d$lf_scheme)) {
    s <- d$lf_scheme[i]
    f <- flat_fishery[i]
    # raw edges of the sample, as the long table would hold them
    raw <- if (isTRUE(d$lf_native_i[i])) grid else d$lf_scheme_edges[[s]]
    native <- isTRUE(d$lf_native_i[i])
    # 0.2.0 applies minbin/maxbin to samples on the model grid only; under the
    # proposed rule min_size/max_size apply to every sample. Here: the fleet's
    # likelihood row, as the adapter would write it.
    min_size <- grid[d$lf_minbin[f]]
    max_size <- grid[d$lf_maxbin[f]]
    m <- map_sample(raw, grid, min_size, max_size, tails, tol)
    max_m <- max(max_m, abs(m$matrix - d$lf_rebin_s[[s]]))
    max_e <- max(max_e, if (length(m$edges) == length(d$lf_scheme_edges[[s]]))
      abs(m$edges - d$lf_scheme_edges[[s]]) else Inf)
    keys[i] <- paste(signif(m$edges, 12), collapse = ",")
    pairs[i] <- paste(f, keys[i])
  }
  data.frame(dataset = name, type = "length", n_obs = length(d$lf_scheme),
             n_fleets = length(d$lf_fishery_f),
             n_native = sum(d$lf_native_i),
             schemes_0.2.0 = length(d$lf_rebin_s),
             matrices_rule = length(unique(keys)),
             fleet_matrix_pairs = length(unique(pairs)),
             max_abs_matrix_diff = max_m, max_abs_edge_diff = max_e,
             note = "")
}

`%||%` <- function(a, b) if (is.null(a)) b else a

datasets <- c("opal_baseline_data", "io_yft_data", "wcpo_bet_data", "opaka_data")
env <- new.env()
out <- list()
for (nm in datasets) {
  ok <- tryCatch({ utils::data(list = nm, package = "opal", envir = env); TRUE },
                 warning = function(w) FALSE, error = function(e) FALSE)
  if (!ok || !exists(nm, envir = env)) next
  d <- get(nm, envir = env)
  out[[nm]] <- compare_lf(nm, d)
}
res <- do.call(rbind, lapply(out, function(x) { x[setdiff(c("dataset","type","n_obs",
  "n_fleets","n_native","schemes_0.2.0","matrices_rule","fleet_matrix_pairs",
  "max_abs_matrix_diff","max_abs_edge_diff","note"), names(x))] <- NA; x[c("dataset","type","n_obs",
  "n_fleets","n_native","schemes_0.2.0","matrices_rule","fleet_matrix_pairs",
  "max_abs_matrix_diff","max_abs_edge_diff","note")] }))
print(res, row.names = FALSE)
write.csv(res, file.path(here, "mapping.csv"), row.names = FALSE)
