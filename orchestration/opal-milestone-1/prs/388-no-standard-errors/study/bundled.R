S <- commandArgs(TRUE)[1]; source(file.path(S, "common.R"))
m <- commandArgs(TRUE)[2]
get <- function(n) { e <- new.env(); utils::data(list = n, package = "opal", envir = e); e[[n]] }
x <- q(switch(m,
  baseline = opal_obj(get("opal_baseline_data"), get("opal_baseline_parameters"), get("opal_baseline_map"),
                      bounds = get("opal_baseline_bounds")),
  flat = { i <- opaka_quickstart_inputs(); d <- i$data; d$priors$par_sel <- NULL
    map <- i$map; mm <- matrix(as.integer(map$par_sel), 3); mm[1, 3] <- 100L; map$par_sel <- factor(mm)
    opal_obj(d, i$parameters, map) }))
x <- q(opal_build(x))
out <- NULL
add <- function(r) { out <<- rbind(out, r); print(r, row.names = FALSE); flush(stdout()); saveRDS(out, file.path(S, paste0(m, ".rds"))) }
best <- q(opal_fit(x, check = FALSE))
ref <- state(best); add(row(paste(m, "fitted"), ref, ref))
for (k in c(1, 3, 10, 30)) add(row(sprintf("%s, nlminb stopped at %d", m, k),
  state(q(opal_fit(x, control = list(iter.max = k, eval.max = 2 * k), check = FALSE, newton_steps = 0L))), ref))
for (f in c(0.02, 0.1, 0.5)) add(tryCatch(row(sprintf("%s, estimates + %g * N(0,1)", m, f), state(off(best, f)), ref), error = function(e) { cat(conditionMessage(e), "\n"); NULL }))
