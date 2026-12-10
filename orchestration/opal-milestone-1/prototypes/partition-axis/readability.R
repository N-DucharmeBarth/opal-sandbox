# Lines of code per operator in forms A, F and D (non-blank, non-comment
# lines of each operator's function in engine.R, plus each form's setup).
# Usage: Rscript --no-init-file readability.R   (writes readability.csv)
here <- dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))))
exprs <- parse(file.path(here, "engine.R"), keep.source = TRUE)
count <- function(sr) {
  l <- trimws(as.character(sr)); sum(nzchar(l) & !startsWith(l, "#"))
}
rows <- list()
for (e in exprs) {
  if (!is.call(e) || !identical(e[[1]], as.name("<-"))) next
  nm <- as.character(e[[2]]); if (!nm %in% c("ops_A", "ops_F", "ops_D")) next
  body <- e[[3]][[3]]                     # { ... list(...) }
  stmts <- as.list(body)[-1]
  lst <- stmts[[length(stmts)]]           # list(init = ..., ...)
  sr <- attr(body, "srcref")
  setup <- sum(vapply(seq_along(stmts)[-length(stmts)] + 1, function(i) count(sr[[i]]), 1))
  rows[[length(rows) + 1]] <- data.frame(form = sub("ops_", "", nm), operator = "setup", lines = setup)
  for (op in setdiff(names(lst), c("", "hist_dim"))) {
    fn <- eval(lst[[op]])
    rows[[length(rows) + 1]] <- data.frame(form = sub("ops_", "", nm), operator = op,
                                           lines = count(attr(fn, "srcref")))
  }
}
res <- do.call(rbind, rows)
wide <- reshape(res, idvar = "operator", timevar = "form", direction = "wide")
write.csv(wide, file.path(here, "readability.csv"), row.names = FALSE)
print(wide)
