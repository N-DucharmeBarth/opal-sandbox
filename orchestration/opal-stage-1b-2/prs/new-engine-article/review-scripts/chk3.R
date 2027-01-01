suppressMessages(library(opal))
s <- opaka_truth$em$sprseries; cat("SS3 EM depletion 2023 and 2024 rel. 1949:", s$SSB[s$Yr %in% c(2023, 2024)] / s$SSB[s$Yr == 1949], "\n"); print(s[s$Yr %in% c(1949, 1950, 2023), ])
f <- opal_read("my_re_fit1.rds")
for (a in list(list(adapt_delta = 0.95), list(control = list(adapt_delta = 0.95)))) {
  r <- tryCatch({ x <- suppressWarnings(suppressMessages(do.call(opal_mcmc, c(list(f, chains = 1, cores = 1, num_warmup = 30, num_samples = 20, seed = 1, check = FALSE), a)))); "ran" }, error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(names(a), ":", substr(r, 1, 300), "\n")
}
