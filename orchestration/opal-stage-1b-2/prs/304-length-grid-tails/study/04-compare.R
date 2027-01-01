# Tables from the fits of 02-fit.R. Rscript 04-compare.R
source("common.R")
read_fit <- function(case, tails, from = "") {
  f <- paste0("results/fits/", case, "-", tails, from, ".rds")
  if (file.exists(f)) readRDS(f)
}
# The better of the fit from the model's start and the one from the other value's result.
best <- function(case, tails) {
  x <- Filter(Negate(is.null), list(read_fit(case, tails), read_fit(case, tails, "-from-other")))
  if (length(x)) x[[which.min(vapply(x, `[[`, 1, "objective"))]]
}
passed <- function(x) sub(" *[|].*", "", sub("Fit check: ", "", grep("^Fit check", x$check, value = TRUE)[1]))
rel <- function(a, b) 100 * (a / b - 1)
at_age <- function(p) names(p) %in% c("rdev_y", "init_rdev_a")
row <- function(case, A, R, what = "accumulate against renormalise") {
  sa <- A$report$spawning_output; sr <- R$report$spawning_output
  da <- sa / A$report$spawning_output_unfished; dr <- sr / R$report$spawning_output_unfished
  n <- length(sa)
  move <- if (!is.null(R$se)) abs(A$par - R$par) / R$se
  k <- which.max(move)
  data.frame(case = case, objective_r = R$objective, a_minus_r = A$objective - R$objective,
    B0_pct = rel(exp(A$par[["log_B0"]]), exp(R$par[["log_B0"]])),
    SB_last_pct = rel(sa[n], sr[n]), SB_most_pct = max(abs(rel(sa, sr))),
    depletion_last_r = sr[n] / exp(R$par[["log_B0"]]), depletion_last_a = sa[n] / exp(A$par[["log_B0"]]),
    dynamic_last_r = dr[n], dynamic_last_a = da[n],
    most_moved = if (length(k)) sprintf("%s %d", names(move)[k], sum(names(move)[1:k] == names(move)[k])) else NA,
    in_se = if (length(k)) move[[k]] else NA_real_, check_r = passed(R), check_a = passed(A),
    gradient_r = R$gradient, gradient_a = A$gradient, seconds_r = R$seconds, seconds_a = A$seconds,
    ms_r = R$gradient_ms, ms_a = A$gradient_ms, row.names = NULL)
}
cases <- unique(sub("-(renormalise|accumulate).*", "", list.files("results/fits")))
pairs <- lapply(cases, function(case) list(A = best(case, "accumulate"), R = best(case, "renormalise")))
names(pairs) <- cases
pairs <- Filter(function(p) !is.null(p$A) && !is.null(p$R), pairs)
s <- do.call(rbind, lapply(names(pairs), function(n) row(n, pairs[[n]]$A, pairs[[n]]$R)))
write.csv(s, "results/fits-summary.csv", row.names = FALSE)
print(t(s), quote = FALSE, digits = 4)
terms <- do.call(rbind, lapply(names(pairs), function(n) {
  R <- pairs[[n]]$R$report$objective_terms; A <- pairs[[n]]$A$report$objective_terms
  data.frame(case = n, term = names(R), renormalise = unname(R), a_minus_r = unname(A - R)) }))
write.csv(terms, "results/objective-terms.csv", row.names = FALSE)
print(reshape(terms[c("case", "term", "a_minus_r")], idvar = "case", timevar = "term", direction = "wide"),
      digits = 3, row.names = FALSE)
moved <- do.call(rbind, lapply(names(pairs), function(n) {
  R <- pairs[[n]]$R; A <- pairs[[n]]$A
  if (is.null(R$se)) return(NULL)
  z <- (A$par - R$par) / R$se
  d <- data.frame(case = n, parameter = names(z), position = ave(seq_along(z), names(z), FUN = seq_along),
                  renormalise = R$par, accumulate = A$par, in_se = z)
  d[order(-abs(z)), ][1:5, ] }))
write.csv(moved, "results/most-moved.csv", row.names = FALSE)
# A grid cut at one end, against the fit with the whole grid ("renormalise" there).
cut <- grep("_(ends_low|starts_high)$", names(pairs), value = TRUE)
whole <- function(n) pairs[[sub("_(ends_low|starts_high)$", "", n)]]
cut <- Filter(function(n) !is.null(whole(n)), cut)
w <- do.call(rbind, lapply(cut, function(n) do.call(rbind, lapply(c("R", "A"), function(v) {
  W <- whole(n)$R; X <- pairs[[n]][[v]]
  s <- X$report$spawning_output; s0 <- W$report$spawning_output; m <- length(s)
  data.frame(case = n, value = c(R = "renormalise", A = "accumulate")[[v]],
             B0_pct = rel(exp(X$par[["log_B0"]]), exp(W$par[["log_B0"]])), SB_last_pct = rel(s[m], s0[m]),
             SB_most_pct = max(abs(rel(s, s0))),
             dynamic_last = s[m] / X$report$spawning_output_unfished[m],
             dynamic_last_whole = s0[m] / W$report$spawning_output_unfished[m], check = passed(X)) }))))
if (length(cut)) { write.csv(w, "results/cut-grid-against-whole.csv", row.names = FALSE); print(w, digits = 3) }
