args <- commandArgs(TRUE); plan <- args[1]; nm <- "AGE"
devtools::load_all("/home/user/opal", quiet = TRUE)
owd <- setwd("/home/user/opal"); source("data-raw/io-yft-setup.R"); setwd(owd)
inputs <- io_yft_inputs()
control <- list(eval.max = 10000, iter.max = 10000)
p <- inputs[[nm]]$parameters; m <- inputs[[nm]]$map
x <- opal_build(opal_obj(inputs[[nm]]$data, p, m, bounds = io_yft_age_bounds(p, m), control = control))
starts <- opal_jitter(x, n = 12L, seed = 174L)
if (plan == "sel2") x <- opal_update(x, phases = opal_phases(x, par_sel = 2))
out <- paste0("/tmp/claude-0/s/029187950911/scratchpad/yft/AGE12-", plan, ".rds")
rows <- if (file.exists(out)) split(readRDS(out), seq_len(nrow(readRDS(out)))) else list()
names(rows) <- vapply(rows, function(r) r$start, "")
for (s in setdiff(names(starts), names(rows))) {
  t <- system.time(r <- suppressWarnings(opal_fit(x, start = starts[s], newton_steps = 5L,
                                                  check_args = list(gradient_tolerance = 1e-4))))
  o <- r$fit$diagnostics$optimisation
  rows[[s]] <- data.frame(plan = plan, start = s, objective = r$fit$opt$objective,
    conv = r$fit$opt$convergence, max_grad = o$max_gradient, check = isTRUE(r$validation$fit$passes),
    log_B0 = r$fit$opt$par[["log_B0"]], secs = unname(t[3]))
  print(rows[[s]], digits = 10)
  saveRDS(do.call(rbind, rows), paste0("/tmp/claude-0/s/029187950911/scratchpad/yft/AGE12-", plan, ".rds"))
}
