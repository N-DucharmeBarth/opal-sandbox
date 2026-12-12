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

# 0.2.0 arrays for a bundled data list: re-run prep_lf_data() on its samples
# (all on the model grid), as wide input rebuilt from lf_obs_in and lf_n
reprep <- function(d, minbin = NULL, maxbin = NULL, tails = "accumulate") {
  lower <- d$len_bin_start + (0:(d$n_len - 1)) * d$len_bin_width
  counts <- d$lf_obs_in * d$lf_n
  wide <- data.frame(fishery = d$lf_fishery, year = d$lf_year, month = 1L,
                     ts = d$lf_year, counts, check.names = FALSE)
  names(wide)[-(1:4)] <- format(lower, trim = TRUE)
  prep_lf_data(d, wide, lf_switch = d$lf_switch, lf_minbin = minbin,
               lf_maxbin = maxbin, lf_tails = tails)
}

rows <- list()
env <- new.env()
for (nm in c("opal_baseline_data", "io_yft_data")) {
  utils::data(list = nm, package = "opal", envir = env)
  d <- get(nm, envir = env)
  rows[[nm]] <- compare_lf(paste(nm, "(0.2.0 re-prepared)"), suppressMessages(reprep(d)))
  # pooled tails on the grid: minbin 3, maxbin n_len - 4 for every fleet
  n_f <- d$n_fishery
  rows[[paste(nm, "pool")]] <- compare_lf(paste(nm, "(minbin 3, maxbin n-4)"),
    suppressMessages(reprep(d, rep(3L, n_f), rep(d$n_len - 4L, n_f))))
  rows[[paste(nm, "trunc")]] <- compare_lf(paste(nm, "(pooled, truncate)"),
    suppressMessages(reprep(d, rep(3L, n_f), rep(d$n_len - 4L, n_f), "truncate")))
}

# epo-bet O1 (sandbox case study): 2 cm length samples plus 10 cm generalised
# size compositions, two schemes, as fitted
fits <- file.path(here, "..", "..", "..", "..", "case-studies", "epo-bet",
                  "vignettes", "data", "epo-bet-opal-fits.rds")
if (file.exists(fits)) {
  d <- readRDS(fits)$O1$data
  rows[["epo"]] <- compare_lf("epo-bet O1 (as fitted)", d)
  # The difference under the proposed rule: pooled tails on fleets with
  # 10 cm samples. 0.2.0 ignores minbin/maxbin for them; the rule pools.
  sf <- which(vapply(seq_len(d$n_fishery), function(f)
    any(!d$lf_native_i[unlist(lapply(seq_along(d$lf_fishery_f), function(j)
      rep(d$lf_fishery_f[j], d$lf_n_f[j]))) == f]), logical(1)))
  rows[["epo_sf"]] <- data.frame(dataset = "epo-bet O1: fleets with 10 cm samples",
    type = "length", n_obs = NA, n_fleets = length(sf), n_native = NA,
    schemes_0.2.0 = NA, matrices_rule = NA, fleet_matrix_pairs = NA,
    max_abs_matrix_diff = NA, max_abs_edge_diff = NA,
    note = paste("fleets", paste(sf, collapse = " "), "; minbin",
                 paste(unique(d$lf_minbin[sf]), collapse = " "), "maxbin",
                 paste(unique(d$lf_maxbin[sf]), collapse = " ")))
}

# Weight compositions (opal_baseline): 0.2.0's two-stage native mapping
# (length -> weight grid, then pooled rows) versus one stage (length straight
# onto the sample's weight edges, accumulate). Same rows inside; the outer
# rows differ by the predicted mass outside the finite weight grid.
utils::data("opal_baseline_data", package = "opal", envir = env)
d <- env$opal_baseline_data
grid <- d$len_bin_start + (0:d$n_len) * d$len_bin_width
src <- d$lw_a * grid^d$lw_b
wedges <- d$wt_bin_edges
two <- d$wf_rebin_matrix
one <- map_sample(wedges, grid, tails = "accumulate", src = src, snap = FALSE)$matrix
inner <- 2:(nrow(two) - 1)
rows[["wf"]] <- data.frame(dataset = "opal_baseline weight (two-stage vs one-stage)",
  type = "weight", n_obs = d$n_wf %||% length(d$wf_n), n_fleets = length(d$wf_fishery_f),
  n_native = NA, schemes_0.2.0 = 1, matrices_rule = 1, fleet_matrix_pairs = NA,
  max_abs_matrix_diff = max(abs(two - one)),
  max_abs_edge_diff = max(abs(two[inner, ] - one[inner, ])),
  note = sprintf("weight grid %.3g-%.3g kg; converted length range %.3g-%.3g kg; edge diff column = inner rows",
                 wedges[1], tail(wedges, 1), src[1], tail(src, 1)))

res <- do.call(rbind, lapply(rows, function(x) {
  cols <- c("dataset","type","n_obs","n_fleets","n_native","schemes_0.2.0",
            "matrices_rule","fleet_matrix_pairs","max_abs_matrix_diff",
            "max_abs_edge_diff","note")
  x[setdiff(cols, names(x))] <- NA; x[cols] }))
print(res, row.names = FALSE)
write.csv(res, file.path(here, "mapping.csv"), row.names = FALSE)
