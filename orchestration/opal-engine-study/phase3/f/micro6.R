args <- commandArgs(TRUE)
src <- readLines("micro5.R"); k <- grep("^fn <- list", src)
eval(parse(text = src[1:k]))
for (K in 0:5) { options(opal.proto.baranov_steps = K)
  l <- sapply(fn, function(f) { l1 <- lines(run(f, FALSE, d$catch_units_f, 1), c(N0, sel0)); l2 <- lines(run(f, FALSE, d$catch_units_f, 2), c(N0, sel0)); l2 - l1 })
  cat("steps", K, "extra-step lines plain", l[1], "lean", l[2], "\n") }
