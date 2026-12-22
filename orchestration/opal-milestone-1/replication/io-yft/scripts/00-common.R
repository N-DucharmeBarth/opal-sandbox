# Shared set-up for the #320 io-yft replication. Source from the other scripts.
# Needs R 4.6.2 (/opt/renv46) and opal upstream dev installed in OPAL_LIB.
# Run R with --no-init-file (the repository .Rprofile activates renv).
OPAL_LIB = Sys.getenv("OPAL_LIB", "/home/user/rlib320")
.libPaths(c(OPAL_LIB, .libPaths()))
suppressMessages({library(opal); library(data.table)})
root = this.path::this.proj()
rep_dir = file.path(root, "orchestration", "opal-milestone-1", "replication", "io-yft")
out_dir = file.path(rep_dir, "results"); dir.create(out_dir, FALSE, TRUE)
src_contract = new.env(); sys.source(file.path(root, "shared", "ss3-to-opal", "opal-contract.R"), src_contract)

# The stored fits of the case study (contract v6, one season)
stored_fits = list(
  F1_C2    = file.path(root, "case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds"),
  F2_AGESF = Sys.getenv("OPAL_SRC", "/home/user/opal") |> file.path("inst/extdata/io_yft_age_sf_fit.rds"))
calendar = list(first_year = 1, dt = 0.25)   # as opal's own tests use for io_yft

load_stored = function(id) {
  p = stored_fits[[id]]; x = opal_read(p); src_contract$check_opal_contract(x, p); x }

# Objective and gradient at a parameter vector; quiet
fn_gr = function(obj, par = obj$par) list(fn = obj$fn(par), gr = as.numeric(obj$gr(par)))
