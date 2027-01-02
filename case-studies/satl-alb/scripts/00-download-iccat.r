# Downloads ICCAT's public files for South Atlantic albacore. The raw files are
# not committed (see README.md). They go to a folder outside the repository:
# the ICCAT_RAW environment variable, else the R user cache.
#
# ICCAT asks that the source is acknowledged
# (https://www.iccat.int/Data/Data_protection_ENG.pdf).

raw_dir = Sys.getenv("ICCAT_RAW", tools::R_user_dir("opal-sandbox-iccat", "cache"))
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
options(timeout = 600)

files = data.frame(
  url = c("https://www.iccat.int/Data/t1nc_20260129.zip",
          "https://www.iccat.int/Data/t2size/t2sz/t2sz_ALB1950-2024.zip"),
  md5 = c("6592e98c0f5ad3148ba54f58f1afaa96", "edddfd5b9b0a00a23c3a7264fe05685d"))

for (i in seq_len(nrow(files))) {
  dest = file.path(raw_dir, basename(files$url[i]))
  if (!file.exists(dest)) download.file(files$url[i], dest, mode = "wb")
  # ICCAT may replace a file without changing its name: the committed tables
  # belong to the versions with these checksums (downloaded 2026-12-25)
  if (unname(tools::md5sum(dest)) != files$md5[i])
    warning(basename(dest), " is not the version the committed tables were made from")
  unzip(dest, exdir = raw_dir)
}
message("ICCAT files in ", raw_dir)
