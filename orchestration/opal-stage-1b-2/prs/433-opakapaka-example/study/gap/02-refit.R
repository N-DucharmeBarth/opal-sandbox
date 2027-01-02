a <- commandArgs(TRUE); suppressMessages(library(opal, lib.loc = a[2])); source(file.path(a[1], "gap/ss3.R")); source(file.path(a[1], "gap/engine.R")); em <- read_em(file.path(a[1], "ss3/em")); om <- opaka_truth$om$sprseries; om <- om$SSB[match(1949:2023, om$Yr)]; ssb <- em$ts[1:75, "ssb"]
i <- opaka_quickstart_inputs(); fixed <- readRDS(a[3]); i$data$cpue_data$value <- fixed$data$cpue_data$value; i$parameters$log_cpue_tau <- log(c(.1, .1)) # SS3's expected indices, as em was given
if (length(a) > 4 && a[5] == "fine") i <- fine_inputs(i)
cfg <- suppressMessages(opal_from_legacy(i$data, list(first_year = 1949, dt = 1), i$parameters, i$map)); x <- suppressWarnings(suppressMessages(opal_obj(opal_setup(cfg, engine = "event_walk")))); I <- x$engine_inputs
say <- function(n, f) { q <- f$ssb / ssb; cat(sprintf("%-60s obj %9.3f grad %.0e B0 %5.0f | SSB/em mean %.3f 1950 %.3f 1990 %.3f 2023 %.3f | /om %.3f\n", n, f$objective, f$gradient, f$B0, mean(q), q[2], q[42], q[75], mean(f$ssb / om))); invisible(f) }
V <- list("opal's own engine, unchanged" = NULL, "start, average (switches off)" = list(), "start, selected" = list(within = "selected"), "mid catch only, average" = list(pulses = 1), "mid catch only, selected" = list(pulses = 1, within = "selected"),
 "mid sizes only, selected" = list(sizes = "middle", within = "selected"), "mid catch and sizes, average" = list(pulses = 1, sizes = "middle"), "mid catch and sizes, selected" = list(pulses = 1, sizes = "middle", within = "selected"),
 "2 pulses, mid sizes, index mid, average" = list(pulses = 2, sizes = "middle", index = .5), "2 pulses, mid sizes, index mid, selected" = list(pulses = 2, sizes = "middle", index = .5, within = "selected"),
 "10 pulses, mid sizes, index mid, selected" = list(pulses = 10, sizes = "middle", index = .5, within = "selected"))
k <- as.integer(strsplit(a[4], ",")[[1]]); V <- V[k]; if (length(a) > 5) V <- lapply(V, c, list(sd = as.numeric(a[6])))
# Every variant from the default start, two jitters of it, and the solutions of the others: many have several minima.
inputs_of <- function(v) { sd <- v$sd; v$sd <- NULL; z <- if (is.null(v)) I else do.call(switch_inputs, c(list(I), v)); attr(z, "sd") <- sd; z }
p0 <- x$parameters; if (length(a) > 5) p0$log_cpue_tau[] <- log(as.numeric(a[6]))
free <- which(!is.na(x$map$par_sel)); jit <- function(seed) { set.seed(seed); q <- p0; q$par_sel[free] <- q$par_sel[free] + rnorm(length(free), 0, .4); q$log_B0 <- q$log_B0 + rnorm(1, 0, .2); q }
best <- lapply(V, function(v) NULL); try_from <- function(n, start) { f <- tryCatch(suppressWarnings(fit_inputs(x, inputs_of(V[[n]]), start)), error = function(e) NULL); if (!is.null(f) && is.finite(f$objective) && f$gradient < 1e-3 && (is.null(best[[n]]) || f$objective < best[[n]]$objective - 1e-6)) { f$obj <- NULL; best[[n]] <<- f; TRUE } else FALSE }
for (n in names(V)) for (s in list(p0, jit(1), jit(2))) try_from(n, s)
done <- character(); repeat { new <- FALSE; for (m in names(V)) { id <- paste(m, round(best[[m]]$objective, 3)); if (id %in% done) next; done <- c(done, id); for (n in setdiff(names(V), m)) if (try_from(n, best[[m]]$parameters)) new <- TRUE }; if (!new) break }
for (n in names(V)) { f <- best[[n]]; say(n, f); cat("      free selectivity parameters", round(f$parameters$par_sel[free], 2), "\n") }
saveRDS(lapply(best, function(f) f[c("objective", "gradient", "B0", "ssb", "parameters")]), file.path(a[1], "gap", paste0("best-", if (length(a) > 4) a[5] else "coarse", if (length(a) > 5) a[6], ".rds")))
