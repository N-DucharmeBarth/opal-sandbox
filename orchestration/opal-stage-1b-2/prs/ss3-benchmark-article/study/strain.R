a <- commandArgs(TRUE); q <- function(x) suppressWarnings(suppressMessages(x))
for (f in c("ss3-report.R", "test-model.R", "engine-switches.R")) { library(opal); source(file.path("dev/ss3-benchmark", f)) }
t <- tempfile(); knitr::purl("vignettes/opal-ss3-benchmark.qmd", t, documentation = 1L, quiet = TRUE); l <- readLines(t); at <- grep("^## ----", l)
for (n in c("data", "model", "put-in", "to-fit")) { i <- grep(paste0("label: ", n, "$"), l); q(eval(parse(text = l[i:(min(c(at, length(l) + 1)[c(at, length(l) + 1) > i]) - 1)]))) }
cfg <- q(with_ss3_numbers(opaka_model(observed)))$cfg; cfg$data$indices$sd_log[] <- 1e-4; x <- q(to_fit(cfg))
f <- q(opal_fit(x, newton_steps = 5L)); o <- opal_build(f); gr <- tryCatch(max(abs(o$gr(f$fit$opt$par))), error = function(e) NA); cat("default start: pass", f$validation$fit$passes, "obj", f$fit$opt$objective, "grad", gr, "ratio", mean(opal_report(f)$spawning_output[1:75] / ss3$spawning), "\n"); print(f$validation$fit)
g <- q(opal_fit(x, start = stored$exact_start, newton_steps = 5L)); cat("stored start: pass", g$validation$fit$passes, "obj", g$fit$opt$objective, "\n")
grid <- readRDS(file.path(a[1], "grid.rds")); w <- getFromNamespace(".opal_engine", "opal")
for (k in c("75 today 0.1", "75 today 1e-04", "75 within 0.1", "75 within 1e-04")) { I <- x$engine_inputs; if (grepl("within", k)) I <- within_year(I, 2, "commercial_index"); I$index_records$sd_log[] <- as.numeric(sub(".* ", "", k)); if (grepl("within", k)) .switch$on() else .switch$on(); r <- w(grid[[k]]$parameters, I); n <- names(r)[grepl("nll|lp|penal|prior|like|jnll|components", names(r))]; cat(k, grid[[k]]$objective, "\n"); for (m in n) if (is.numeric(r[[m]])) cat("   ", m, sum(r[[m]]), "\n"); if (!length(n)) print(names(r)) }
f0 <- q(opal_fit(q(to_fit(with_ss3_numbers(opaka_model(observed))$cfg)), newton_steps = 5L)); A <- opal_report(f0); B <- opal_report(g)
cat("NAMES", names(B), "\n"); for (m in names(B)) if (is.numeric(B[[m]]) && grepl("lp|nll|like|prior|pen|compon", m)) cat("CMP", m, sum(A[[m]]), sum(B[[m]]), "\n")
cat("TERMS\n"); print(rbind(A = vapply(A$objective_terms, sum, 0), B = vapply(B$objective_terms, sum, 0)))
ob <- getFromNamespace(".opal_engine_objective", "opal")
for (k in c("75 today 0.1", "75 today 1e-04", "75 within 0.1", "75 within 1e-04", "75 today 0.002", "75 within 0.002")) { I <- x$engine_inputs; if (grepl("within", k)) I <- within_year(I, 2, "commercial_index"); I$index_records$sd_log[] <- as.numeric(sub(".* ", "", k)); tape <- RTMB::MakeADFun(function(p) ob(p, I), grid[[k]]$parameters, map = x$map, silent = TRUE); cat(k, tape$fn(tape$par), ""); z <- tape$report(tape$par)$objective_terms; print(round(vapply(z, sum, 0), 1)) }
