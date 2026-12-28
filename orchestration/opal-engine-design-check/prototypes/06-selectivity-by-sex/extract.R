# Makes `bsh-extract.rds` from the Stock Synthesis report of the North Pacific blue shark
# base case (case-studies/npo-bsh/model-files/ss3/00-s6-base). Needs r4ss; run.R does not.
# Rscript --no-init-file extract.R <folder of the SS3 run>
suppressPackageStartupMessages(library(r4ss))
dir <- commandArgs(TRUE)[1]
r <- SS_output(dir, verbose = FALSE, printstats = FALSE, covar = FALSE, forecast = FALSE)
lengths <- as.numeric(dimnames(r$ALK)[[1]])
ages <- as.numeric(dimnames(r$ALK)[[2]])
up <- order(lengths)
# Age-length keys at mid-year, [length, age, sex]; sex 1 is female.
key <- r$ALK[up, , c("Seas: 1 Sub_Seas: 2 Morph: 1", "Seas: 1 Sub_Seas: 2 Morph: 2")]
ss <- r$sizeselex[r$sizeselex$Factor == "Lsel", ]
# The report lists a curve in the years in which it changes: that of the latest such year.
at_length <- function(fleet, year, sex) {
  rows <- ss[ss$Fleet == fleet & ss$Sex == sex & ss$Yr <= year, ]
  as.numeric(rows[which.max(rows$Yr), -(1:5)])
}
as2 <- r$ageselex[r$ageselex$Factor == "Asel2", ]
n <- r$natage[r$natage$"Beg/Mid" == "M" & r$natage$Era == "TIME", ]
len <- r$lendbase
samples <- unique(len[, c("Fleet", "Yr", "Nsamp_adj")])
fleets <- sort(unique(len$Fleet))
out <- list(
  lengths = sort(lengths) + 2.5, ages = ages, key = key, fleets = fleets,
  names = r$FleetNames[fleets], samples = samples,
  numbers = lapply(1:2, function(s) {
    x <- n[n$Sex == s, ]
    m <- as.matrix(x[, as.character(ages)])
    rownames(m) <- x$Yr
    m
  }),
  curve = lapply(fleets, function(f) {
    years <- sort(unique(samples$Yr[samples$Fleet == f]))
    lapply(1:2, function(s) t(sapply(years, function(y) at_length(f, y, s))))
  }),
  at_age = lapply(fleets, function(f) {
    y <- max(samples$Yr[samples$Fleet == f])
    sapply(1:2, function(s) as.numeric(as2[as2$Fleet == f & as2$Yr == y & as2$Sex == s,
                                           as.character(ages)]))
  }),
  expected = len[, c("Fleet", "Yr", "Sex", "Bin", "Obs", "Exp", "Nsamp_adj")],
  growth = r$Growth_Parameters[, c("Sex", "K", "Linf", "CVmin", "CVmax")],
  source = "North Pacific blue shark base case, Stock Synthesis report (00-s6-base)")
saveRDS(out, "bsh-extract.rds")
