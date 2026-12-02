# Install R packages from source through `git clone`, for containers where
# CRAN and package-manager hosts are blocked but GitHub is reachable.
#
#   Rscript install-from-mirrors.R <renv.lock> [extra ...]
#
# Every package in <renv.lock> is installed at its locked version: CRAN
# packages from the github.com/cran mirror (one tag per CRAN release), GitHub
# packages at their RemoteSha. Each `extra` is a CRAN package name (latest
# release on the mirror) or `github:owner/repo` (default branch). Dependencies
# (Depends, Imports, LinkingTo) are resolved recursively: a locked version
# when the lock has one, otherwise the mirror's latest release. Packages
# already installed at the wanted version are skipped, so a failed run can be
# restarted. Sources are cloned under $WORK_SRC (default: a temporary folder).

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("Usage: install-from-mirrors.R <renv.lock> [extra ...]")
lock_file <- args[[1]]
extras <- args[-1]
src_root <- Sys.getenv("WORK_SRC", file.path(tempdir(), "mirror-src"))
dir.create(src_root, recursive = TRUE, showWarnings = FALSE)
lib <- .libPaths()[[1]]
base_pkgs <- rownames(installed.packages(priority = "base"))

run <- function(cmd, args, env = character()) {
  status <- system2(cmd, args, env = env)
  if (!identical(status, 0L)) {
    stop(sprintf("Failed: %s %s", cmd, paste(args, collapse = " ")), call. = FALSE)
  }
}

installed_version <- function(pkg) {
  d <- system.file("DESCRIPTION", package = pkg, lib.loc = lib)
  if (!nzchar(d)) return(NA_character_)
  unname(read.dcf(d, fields = "Version")[1, 1])
}

# Source specification: where to clone, which ref, which version is wanted.
cran_spec <- function(pkg, version = NA_character_) {
  list(pkg = pkg, url = sprintf("https://github.com/cran/%s", pkg),
       ref = version, sha = NA_character_, version = version)
}
github_spec <- function(owner, repo, sha = NA_character_, version = NA_character_) {
  list(pkg = repo, url = sprintf("https://github.com/%s/%s", owner, repo),
       ref = NA_character_, sha = sha, version = version)
}

# git gives every file the checkout time, so man/*.Rd can look newer than the
# pre-built build/partial.rdb, and R would then rerun the build-stage \Sexpr
# code (which needs packages such as Rdpack). Make build/ the newest.
touch_built <- function(dir) {
  built <- list.files(file.path(dir, "build"), full.names = TRUE)
  if (length(built)) Sys.setFileTime(built, Sys.time() + 60)
  dir
}

fetch <- function(spec) {
  dir <- file.path(src_root, spec$pkg)
  if (file.exists(file.path(dir, "DESCRIPTION"))) return(touch_built(dir))
  unlink(dir, recursive = TRUE)
  if (!is.na(spec$sha)) {
    run("git", c("init", "-q", dir))
    run("git", c("-C", dir, "fetch", "-q", "--depth", "1", spec$url, spec$sha))
    run("git", c("-C", dir, "checkout", "-q", "FETCH_HEAD"))
  } else if (!is.na(spec$ref)) {
    run("git", c("-c", "advice.detachedHead=false", "clone", "-q", "--depth", "1",
                 "-b", spec$ref, spec$url, dir))
  } else {
    run("git", c("clone", "-q", "--depth", "1", spec$url, dir))
  }
  touch_built(dir)
}

dependencies <- function(dir) {
  d <- read.dcf(file.path(dir, "DESCRIPTION"))
  fields <- intersect(c("Depends", "Imports", "LinkingTo"), colnames(d))
  x <- unlist(strsplit(paste(d[1, fields], collapse = ","), ","))
  x <- trimws(sub("\\(.*$", "", trimws(x)))
  setdiff(unique(x[nzchar(x)]), c("R", base_pkgs))
}

# Bootstrap jsonlite (no dependencies) to read the lock file.
lock_json <- function(file) {
  if (is.na(installed_version("jsonlite"))) {
    txt <- readLines(file, warn = FALSE)
    i <- grep('"jsonlite": \\{', txt)
    v <- if (length(i)) sub('.*"Version": "([^"]+)".*', "\\1",
                           grep('"Version"', txt[i:(i + 5L)], value = TRUE)[1])
         else NA_character_
    run("R", c("CMD", "INSTALL", fetch(cran_spec("jsonlite", v))))
  }
  jsonlite::fromJSON(file, simplifyVector = FALSE)
}

lock <- lock_json(lock_file)$Packages
specs <- list()
for (p in lock) {
  specs[[p$Package]] <- if (identical(p$Source, "GitHub")) {
    github_spec(p$RemoteUsername, p$RemoteRepo, p$RemoteSha, p$Version)
  } else {
    cran_spec(p$Package, p$Version)
  }
}
targets <- names(specs)
for (e in extras) {
  if (startsWith(e, "github:")) {
    or <- strsplit(sub("^github:", "", e), "/", fixed = TRUE)[[1]]
    if (is.null(specs[[or[2]]])) specs[[or[2]]] <- github_spec(or[1], or[2])
    targets <- c(targets, or[2])
  } else {
    if (is.null(specs[[e]])) specs[[e]] <- cran_spec(e)
    targets <- c(targets, e)
  }
}

# Up to date: installed at the wanted version, or at any version when none is
# pinned (an unpinned recommended package that ships with R is kept).
up_to_date <- function(spec) {
  v <- installed_version(spec$pkg)
  !is.na(v) && (is.na(spec$version) || identical(v, spec$version) ||
                identical(v, mirror_version(spec)))
}

# Version in the checked-out source, when it is already cloned. A mirror tag
# can hold another release than its name (cran/foreign's 0.8-92 tag is
# 0.8-91); once that is installed, reinstalling it would change nothing.
mirror_version <- function(spec) {
  d <- file.path(src_root, spec$pkg, "DESCRIPTION")
  if (!file.exists(d)) return(NA_character_)
  unname(read.dcf(d, fields = "Version")[1, 1])
}

order <- character()
visiting <- character()
visit <- function(pkg) {
  if (pkg %in% order || pkg %in% base_pkgs) return(invisible())
  if (pkg %in% visiting) stop("Dependency cycle at ", pkg, call. = FALSE)
  if (is.null(specs[[pkg]])) specs[[pkg]] <<- cran_spec(pkg)
  spec <- specs[[pkg]]
  if (up_to_date(spec)) {
    order <<- c(order, pkg)  # installed: its dependencies are too
    return(invisible())
  }
  visiting <<- c(visiting, pkg)
  for (dep in dependencies(fetch(spec))) visit(dep)
  visiting <<- setdiff(visiting, pkg)
  order <<- c(order, pkg)
}
for (t in unique(targets)) visit(t)

todo <- Filter(function(p) !up_to_date(specs[[p]]), order)
cat(sprintf("%d packages to install from source\n", length(todo)))
for (i in seq_along(todo)) {
  pkg <- todo[[i]]
  cat(sprintf("[%d/%d] %s %s\n", i, length(todo), pkg,
              if (is.na(specs[[pkg]]$version)) "(latest)" else specs[[pkg]]$version))
  # RcppParallel's bundled TBB build fails under a parallel make.
  env <- if (pkg == "RcppParallel") "MAKEFLAGS=" else character()
  dir <- fetch(specs[[pkg]])
  # Remove what an earlier failed build left (object files, generated
  # Makevars) so a restarted run builds from the pristine source.
  run("git", c("-C", dir, "clean", "-q", "-f", "-d", "-x"))
  run("R", c("CMD", "INSTALL", "--preclean", "--no-test-load", dir), env = env)
}

# Report every installed version that differs from the one wanted.
differs <- Filter(function(p) {
  v <- installed_version(p)
  !is.na(specs[[p]]$version) && !identical(v, specs[[p]]$version)
}, unique(order))
for (p in differs) {
  cat(sprintf("Note: %s %s installed, %s wanted\n", p,
              installed_version(p), specs[[p]]$version))
}
cat("Done.\n")
