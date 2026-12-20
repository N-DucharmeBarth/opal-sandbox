.libPaths(c("/home/user/lib-proto", .libPaths()))
suppressMessages({library(opal); library(RTMB)})
na <- 28; nf <- 20
lines <- function(f, x) { tp <- MakeTape(f, x); tf <- tempfile(); sink(tf); tp$print(); sink(); n <- length(readLines(tf)); unlink(tf); n }
x0 <- runif(na) + 0.5
inc <- function(nm, f1, f2) cat(sprintf("%-42s incremental per extra use: %d\n", nm, lines(f2, x0) - lines(f1, x0)))
inc("x + numeric 0.1", function(x) sum(x + 0.1), function(x) sum((x + 0.1) + 0.1))
inc("1 - x numeric", function(x) sum(1 - x), function(x) sum(1 - (1 - x)))
inc("x + hoisted AD vec", function(x) { k <- AD(rep(0.1, na)); sum(x + k) }, function(x) { k <- AD(rep(0.1, na)); sum((x + k) + k) })
inc("1 - x, one_ad vec hoisted", function(x) { o <- AD(rep(1, na)); sum(o - x) }, function(x) { o <- AD(rep(1, na)); sum(o - (o - x)) })
inc("x + hoisted AD scalar", function(x) { k <- AD(0.1); sum(x + k) }, function(x) { k <- AD(0.1); sum((x + k) + k) })
inc("x * hoisted AD scalar", function(x) { k <- AD(1.1); sum(x * k) }, function(x) { k <- AD(1.1); sum((x * k) * k) })
inc("x * numeric", function(x) sum(x * 1.1), function(x) sum((x * 1.1) * 1.1))
inc("x + x", function(x) sum(x + x), function(x) sum((x + x) + x))
inc("logspace_add(x, 0)", function(x) sum(logspace_add(x, 0)), function(x) sum(logspace_add(logspace_add(x, 0), 0)))
inc("logspace_add(x, zero_ad vec)", function(x) { z <- AD(rep(0, na)); sum(logspace_add(x, z)) }, function(x) { z <- AD(rep(0, na)); sum(logspace_add(logspace_add(x, z), z)) })
inc("log1p(exp(x))", function(x) sum(log1p(exp(x))), function(x) sum(log1p(exp(log1p(exp(x))))))
inc("softplus via expm1?", function(x) sum(exp(x)), function(x) sum(exp(exp(x))))
