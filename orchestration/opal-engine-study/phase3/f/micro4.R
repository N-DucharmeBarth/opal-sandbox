.libPaths(c("/home/user/lib-proto", .libPaths()))
suppressMessages({library(opal); library(RTMB)})
na <- 28
lines <- function(f, x) { tp <- MakeTape(f, x); tf <- tempfile(); sink(tf); tp$print(); sink(); n <- length(readLines(tf)); unlink(tf); n }
x0 <- runif(na) + 0.5
inc <- function(nm, f1, f2) cat(sprintf("%-42s one use: %d  extra use: %d\n", nm, lines(f1, x0) - lines(function(x) sum(x), x0), lines(f2, x0) - lines(f1, x0)))
inc("x + AD(force) vec", function(x) { k <- AD(rep(0.1, na), force = TRUE); sum(x + k) }, function(x) { k <- AD(rep(0.1, na), force = TRUE); sum((x + k) + k) })
inc("x + AD(force) scalar", function(x) { k <- AD(0.1, force = TRUE); sum(x + k) }, function(x) { k <- AD(0.1, force = TRUE); sum((x + k) + k) })
inc("x * AD(force) scalar", function(x) { k <- AD(1.1, force = TRUE); sum(x * k) }, function(x) { k <- AD(1.1, force = TRUE); sum((x * k) * k) })
inc("1 - x, one force vec", function(x) { o <- AD(rep(1, na), force = TRUE); sum(o - x) }, function(x) { o <- AD(rep(1, na), force = TRUE); sum(o - (o - x)) })
inc("logspace_add(x, zero force vec)", function(x) { z <- AD(rep(0, na), force = TRUE); sum(logspace_add(x, z)) }, function(x) { z <- AD(rep(0, na), force = TRUE); sum(logspace_add(logspace_add(x, z), z)) })
inc("x + 0.1 (plain numeric)", function(x) sum(x + 0.1), function(x) sum((x + 0.1) + 0.1))
inc("x + x", function(x) sum(x + x), function(x) sum((x + x) + x))
