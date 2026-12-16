# shared/setup

* `install-r-opal.sh`, `install-from-mirrors.R`: full R 4.6.2 + opal + r4ss +
  Quarto build into `/opt/renv46` (about 40 min on 4 cores).
* `install-r-opal-fast.sh`: downloads the prebuilt `/opt/renv46` instead
  (a few minutes), verifies its checksum, runs `check-r-env.sh`, and falls
  back to the full build on any failure. The release is the one tagged
  `r-env-<date>-<first 8 hex of sha256 of r-env-recipe.txt>`. It writes
  that hash to `/opt/renv46/.r-env-recipe` and reuses an existing prefix only
  when the hash matches and the check passes. An exported `OPAL_REF` other
  than the recipe's goes straight to the full build.
* `r-env-recipe.txt`: what the environment contains. **Change it whenever
  `install-r-opal.sh` or `install-from-mirrors.R` would install something
  else** (R, `OPAL_REF`, conda packages, extra R packages); the tag then
  changes, the fast script falls back to the full build, and
  `.github/workflows/r-env-release.yaml` builds the next release (push to
  `main` touching `shared/setup/`, or dispatch it; one build runs at a time).
* `check-r-env.sh [prefix]`: R, opal/RTMB/TMB versions, the opakapaka
  quickstart fit (objective compared with opal's bundled fit) and Quarto.

The prebuilt tree contains conda prefix paths, so it only works at
`/opt/renv46`. Release assets are limited to 2 GB (the tarball is ~770 MB).
