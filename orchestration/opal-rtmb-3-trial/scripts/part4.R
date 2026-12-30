a <- commandArgs(TRUE); v <- a[1]; n <- a[2]; mode <- a[3]; from <- a[4]
S <- "/tmp/claude-0/s/324038769730/scratchpad"; d <- file.path(S, "p4"); dir.create(d, FALSE)
suppressMessages({library(opal); library(RTMB)})
stopifnot(format(packageVersion("RTMB")) == c(old="2.0", new="3.0")[[n]],
          format(packageVersion("TMB")) == c(old="1.9.25", new="1.9.27")[[n]])
opk <- opaka_quickstart_inputs()
e <- new.env(); for (nm in c("io_yft_data","io_yft_parameters","io_yft_map")) utils::data(list=nm, package="opal", envir=e)
if (mode == "save") {
  map <- opk$map; map$rdev_y <- factor(seq_along(opk$parameters$rdev_y))
  fits <- list(opaka_fe = opal_fit(opal_obj(opk$data, opk$parameters, map = opk$map)),
    opaka_re = opal_fit(opal_obj(opk$data, opk$parameters, map = map, random = "rdev_y")),
    io_yft = opal_fit(opal_obj(e$io_yft_data, e$io_yft_parameters, map = e$io_yft_map)))
  for (k in names(fits)) {
    opal_save(fits[[k]], file.path(d, sprintf("%s-%s-%s.rds", v, n, k)), overwrite = TRUE)
    o <- opal_rtmb(fits[[k]]); par <- fits[[k]]$fit$opt$par
    saveRDS(list(par = par, f = o$fn(par), g = as.vector(o$gr(par)), rep = o$report(o$env$last.par)),
            file.path(d, sprintf("ref-%s-%s-%s.rds", v, n, k)))
    o$fn(par); saveRDS(o, file.path(d, sprintf("raw-%s-%s-%s.rds", v, n, k)))
  }
} else for (k in c("opaka_fe","opaka_re","io_yft")) {
  file <- file.path(d, sprintf("%s-%s-%s.rds", v, from, k))
  ref <- readRDS(file.path(d, sprintf("ref-%s-%s-%s.rds", v, from, k)))
  for (integ in c("portable", "exact")) for (rebuild in c(FALSE, TRUE)) {
    msg <- character()
    r <- withCallingHandlers(tryCatch({
      x <- opal_read(file, rebuild = rebuild, integrity = integ)
      o <- opal_rtmb(x)
      same <- c(f = isTRUE(all.equal(o$fn(ref$par), ref$f, tolerance = 0)),
                g = identical(as.vector(o$gr(ref$par)), ref$g),
                rep = identical(o$report(o$env$last.par), ref$rep))
      paste("read; identical:", paste(names(same), same, collapse = " "))
    }, error = function(e) paste("ERROR:", conditionMessage(e))),
      warning = function(w) { msg <<- c(msg, paste("W:", conditionMessage(w))); invokeRestart("muffleWarning") },
      message = function(m) { msg <<- c(msg, paste("M:", trimws(conditionMessage(m)))); invokeRestart("muffleMessage") })
    cat(v, from, "->", n, k, integ, "rebuild", rebuild, "|", r, "\n"); for (m in unique(msg)) cat("    ", substr(m, 1, 300), "\n")
  }
  r <- tryCatch({ o <- readRDS(file.path(d, sprintf("raw-%s-%s-%s.rds", v, from, k)))
    paste("raw obj: f identical", identical(o$fn(ref$par), ref$f), "g", identical(as.vector(o$gr(ref$par)), ref$g)) },
    error = function(e) paste("raw obj ERROR:", conditionMessage(e)))
  cat(v, from, "->", n, k, "|", r, "\n")
}
