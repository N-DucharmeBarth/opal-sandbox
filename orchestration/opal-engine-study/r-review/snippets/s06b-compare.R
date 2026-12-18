# Claim 6: compare s06 outputs of 8ee5dd9 and 8ee5dd9 + patch 0001; also print the code lines that drop posfun()'s capped value.
a <- read.csv("../output/s06-rlib8ee.csv"); b <- read.csv("../output/s06-rlibfix.csv")
d <- data.frame(model = a$model, obj_8ee = a$objective, diff = as.numeric(b$objective) - as.numeric(a$objective),
  identical_digits = a$objective == b$objective, max_hrate = signif(a$max_hrate, 4), lp_penalty = signif(a$lp_penalty, 3), tape_8ee = a$tape_ops,
  tape_fix = b$tape_ops, tape_change = sprintf("%+.1f%%", 100 * (b$tape_ops / a$tape_ops - 1)))
print(d, right = FALSE)
src <- readLines("/home/user/opal-r/R/dynamics.R"); i <- grep("posfun\\(|tmp\\$", src); cat(sprintf("R/dynamics.R:%d: %s\n", i, trimws(src[i])), sep = "")
