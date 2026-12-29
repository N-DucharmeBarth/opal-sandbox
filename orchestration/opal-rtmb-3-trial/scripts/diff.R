S <- "/tmp/claude-0/s/324038769730/scratchpad"
flat <- function(x, pre = "") { if (is.list(x)) { nm <- names(x); if (is.null(nm)) nm <- seq_along(x)
  unlist(lapply(seq_along(x), function(i) flat(x[[i]], paste0(pre, "$", nm[i]))), recursive = FALSE) } else setNames(list(x), pre) }
cmp <- function(a, b) { fa <- flat(a); fb <- flat(b)
  if (!identical(names(fa), names(fb))) return(list(structure = setdiff(union(names(fa), names(fb)), intersect(names(fa), names(fb)))))
  res <- lapply(names(fa), function(k) { x <- fa[[k]]; y <- fb[[k]]
    if (identical(x, y)) return(NULL)
    if (is.numeric(x) && length(x) == length(y)) { x <- as.numeric(x); y <- as.numeric(y)
      if (!identical(is.na(x), is.na(y))) return(data.frame(k = k, abs = NA, rel = NA))
      d <- abs(x - y); d[!is.finite(d)] <- 0
      data.frame(k = k, abs = max(d, 0, na.rm = TRUE), rel = max(d / pmax(abs(x), 1), 0, na.rm = TRUE))
    } else data.frame(k = k, abs = NA, rel = NA) })
  list(n = length(fa), diff = do.call(rbind, res)) }
a <- commandArgs(TRUE)
x <- readRDS(a[1]); y <- readRDS(a[2])
for (m in names(x)) { r <- cmp(x[[m]], y[[m]])
  if (!is.null(r$structure)) { cat(m, "structure differs:", head(r$structure), "\n"); next }
  if (is.null(r$diff)) cat(m, ": identical (", r$n, "elements )\n") else {
    cat(m, ":", nrow(r$diff), "of", r$n, "differ; max abs", max(r$diff$abs, na.rm = TRUE), "max rel", max(r$diff$rel, na.rm = TRUE), "\n")
    print(head(r$diff[order(-r$diff$rel, na.last = FALSE), ], 6)) } }
