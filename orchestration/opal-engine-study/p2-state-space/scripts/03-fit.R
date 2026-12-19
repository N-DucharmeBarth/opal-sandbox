# Usage: Rscript --no-init-file 03-fit.R <ss|cur> <T> [cap_minutes=45]
a <- commandArgs(TRUE); form <- a[1]; T <- as.integer(a[2]); cap <- if (length(a) >= 3) as.numeric(a[3]) else 45
comp <- if (length(a) >= 4) as.integer(a[4]) else if (form == "ss") 0L else 1L
here <- Sys.getenv("P2_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space")
source(file.path(here, "scripts/model.R")); invisible(TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB"))
hwm <- function() as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024 / 1024
lab <- sprintf("fit-%s-T%04d-c%d", form, T, comp); dat <- subset_data(readRDS(file.path(here, "output/simdata.rds")), T)
f <- make_nll(dat, form, TRUE); p <- init_par(dat, form, TRUE, truth = FALSE)
# start fixed effects away from the truth
p$logR0 <- log(5e2); p$log_sigR <- log(0.8); p$log_sigN <- log(0.3); p$sel_a50 <- c(3, 5, 4); p$log_q <- log(c(5e-4, 5e-4)); p$log_sigI <- log(0.4)
t0 <- proc.time()[[3]]; obj <- MakeADFun(f, p, random = random_names(form, TRUE), silent = TRUE); t_build <- proc.time()[[3]] - t0
nfn <- 0L; ngr <- 0L; tr <- list(); start <- proc.time()[[3]]
fn <- function(x) { if (proc.time()[[3]] - start > cap * 60) stop("time cap"); nfn <<- nfn + 1L; obj$fn(x) }
gr <- function(x) { ngr <<- ngr + 1L; obj$gr(x) }
cat(sprintf("[%s] built %.1fs, k=%d, fixed=%d, start obj %.2f\n", lab, t_build, length(obj$env$random), length(obj$par), obj$fn())); start <- proc.time()[[3]]
it <- 0L; ctl <- list(iter.max = 300, eval.max = 500, trace = 1)
out <- capture.output(opt <- try(nlminb(obj$par, fn, gr, control = ctl), silent = TRUE))
el <- proc.time()[[3]] - start; writeLines(out, file.path(here, "logs", paste0(lab, "-trace.log")))
R <- list(label = lab, compress = comp, form = form, T = T, k = length(obj$env$random), build = t_build, elapsed_s = el, nfn = nfn, ngr = ngr, hwm = hwm(), cap_min = cap)
if (inherits(opt, "try-error")) { R$status <- as.character(opt) } else {
  R$status <- "ok"; R$convergence <- opt$convergence; R$message <- opt$message; R$iterations <- opt$iterations; R$evaluations <- opt$evaluations; R$objective <- opt$objective
  R$max_gr <- max(abs(obj$gr(opt$par))); R$par <- opt$par
  R$truth <- unlist(true_par); }
R$trace_tail <- tail(out, 3); print(R[setdiff(names(R), "par")]); if (!is.null(R$par)) { cat("est\n"); print(R$par); cat("true\n"); print(R$truth) }
saveRDS(R, file.path(here, "output", paste0(lab, ".rds")))
