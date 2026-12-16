cache <- "/home/user/opal-documentation/assets/cached/bet"
b <- readRDS(file.path(cache, "opal_bet_fit.rds"))
cat("== opal_bet_fit.rds: class", class(b), "\n"); print(names(b))
cat("source:", b$source %||% "NULL", "\n")
for (k in c("opt","diagnostics","metadata","settings","control","mcmc","session","opal_version","opal_sha")) if (!is.null(b[[k]])) { cat("--", k, "\n"); str(b[[k]], max.level = 1, list.len = 40) }
if (!is.null(b$data)) { cat("-- data names\n"); print(names(b$data)) }
if (!is.null(b$parameters)) { cat("-- parameters\n"); str(b$parameters, max.level=1) }
if (!is.null(b$map)) { cat("-- map\n"); print(sapply(b$map, function(z) sum(!is.na(z)))) }
r <- readRDS(file.path(cache, "bet_reweight_directional_moderate", "wf_index_results.rds"))
cat("== wf_index_results.rds: class", class(r), "len", length(r), "\n"); print(names(r))
r1 <- r[[1]]; print(names(r1)); if (!is.null(r1$fit)) { print(names(r1$fit)); }
str(r1[setdiff(names(r1), "fit")], max.level = 1, list.len = 40)
a <- readRDS(file.path(cache, "agg6_dw0p1", "agg6_result.rds"))
cat("== agg6_result.rds\n"); print(names(a)); print(names(a$result)); if (!is.null(a$result$fit)) print(names(a$result$fit))
str(a[setdiff(names(a), "result")], max.level = 1, list.len = 40)
s <- readRDS(file.path(cache, "opal_bet_agg6_summary.rds")); cat("== agg6 summary\n"); print(names(s)); str(s[[1]], max.level=1, list.len=30)
for (f in list.files(file.path(cache), pattern = "^wcpo_bet_xmodel", full.names = TRUE)) { x <- readRDS(f); cat("==", basename(f), "\n"); print(head(x, 3)); if (is.data.frame(x)) print(unique(x$model)) }
for (f in list.files("/home/user/opal-documentation/assets/cached/pres", pattern = "^bet", full.names = TRUE)) { x <- readRDS(f); cat("==", basename(f), class(x), "\n"); str(x, max.level = 1, list.len = 20) }
