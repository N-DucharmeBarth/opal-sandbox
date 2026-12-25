# Downloads ICCAT's public files for Atlantic bigeye tuna. The raw files are
# not committed (see README.md). They go to a folder outside the repository:
# the ICCAT_RAW environment variable, else the R user cache.
#
# ICCAT asks that the source is acknowledged
# (https://www.iccat.int/Data/Data_protection_ENG.pdf).

raw_dir = Sys.getenv("ICCAT_RAW", tools::R_user_dir("opal-sandbox-iccat", "cache"))
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
options(timeout = 600)

files = data.frame(
  url = c("https://www.iccat.int/Data/Catdis/cdis5024_bySpecies.zip",
          "https://www.iccat.int/Data/t2size/t2sz/t2sz_BET1950-2024.zip"),
  md5 = c("710710e3b0445f7ed62937fe0403a8de", "e9d5c20c50774b800b7dfd0951d29c15"))

for (i in seq_len(nrow(files))) {
  dest = file.path(raw_dir, basename(files$url[i]))
  if (!file.exists(dest)) download.file(files$url[i], dest, mode = "wb")
  # ICCAT may replace a file without changing its name: the committed tables
  # belong to the versions with these checksums (downloaded 2026-12-25)
  if (unname(tools::md5sum(dest)) != files$md5[i])
    warning(basename(dest), " is not the version the committed tables were made from")
  unzip(dest, exdir = raw_dir)
}
# the catch file holds one zip per species
unzip(file.path(raw_dir, "cdis5024-BET.zip"), exdir = raw_dir)
message("ICCAT files in ", raw_dir)
