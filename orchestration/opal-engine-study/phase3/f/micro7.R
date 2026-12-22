args <- commandArgs(TRUE)
src <- readLines("micro5.R"); k <- grep("^fn <- list", src)
eval(parse(text = src[1:k]))
Cdat[] <- 0; act <- c(1:14); Cdat[act] <- 10 * runif(14) * ifelse(units[act] == 1, 1, 0.1)
x0 <- c(N0, sel0)
prof <- function(f, ps) { tp <- MakeTape(run(f, ps, d$catch_units_f, 1), x0); tf <- tempfile(); sink(tf); tp$print(); sink(); l <- readLines(tf); unlink(tf)
  op <- sub(".*= *([A-Za-z0-9_:<>]+).*", "\\1", l); sort(table(op), decreasing = TRUE) }
for (nm in c("lean")) { cat(nm, "\n"); print(head(prof(fn[[nm]], FALSE), 18)) }
cat("total lean 1 step:", lines(run(fn$lean, FALSE, d$catch_units_f, 1), x0), " 2 steps:", lines(run(fn$lean, FALSE, d$catch_units_f, 2), x0), "\n")
cat("total plain 1 step:", lines(run(fn$plain, FALSE, d$catch_units_f, 1), x0), " 2 steps:", lines(run(fn$plain, FALSE, d$catch_units_f, 2), x0), "\n")
