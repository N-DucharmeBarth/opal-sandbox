suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
one <- function(label, fit) {
  msg <- character()
  e <- tryCatch(withCallingHandlers(suppressWarnings(opal_estimates(fit)), message = function(m) {
    msg <<- c(msg, sub("^opal_estimates_", "", class(m)[1L])); invokeRestart("muffleMessage") }),
    error = function(err) conditionMessage(err))
  if (is.character(e)) return(cat(label, ": error:", substr(e, 1, 150), "\n"))
  raw <- tryCatch(sum(is.finite(q(summary(q(opal:::.opal_estimates_sdreport(fit)), "fixed"))[, 2])), error = function(err) NA)
  chk <- tryCatch(q(opal_check(fit))$validation$fit, error = function(err) NULL)
  cat(label, ": rows", nrow(e), "| NA se", sum(is.na(e$se)), "| sdreport finite fixed", raw,
      "| check passes", isTRUE(chk$passes), "|", paste(msg, collapse = "+"),
      "| held", paste(head(e$label[e$at_bound %in% TRUE], 6), collapse = ","), "\n")
}
for (f in c("opaka_quickstart_fit.rds", "assessment_example.rds", "io_yft_age_sf_fit.rds")) {
  fit <- tryCatch(q(opal_read(system.file("extdata", f, package = "opal"))), error = identity)
  if (inherits(fit, "error")) cat(f, conditionMessage(fit), "\n") else one(f, fit)
}
for (case in c("npo-bsh", "swpo-alb", "npo-swo", "epo-bet")) {
  dir <- file.path("/home/user/opal-sandbox/case-studies", case, "vignettes/data")
  for (file in list.files(dir, "opal-fits.*rds$")) {
    o <- readRDS(file.path(dir, file))
    for (n in names(o)) if (inherits(o[[n]], "opal_obj")) one(paste(sub(".rds", "", file), n), o[[n]])
  }
}
