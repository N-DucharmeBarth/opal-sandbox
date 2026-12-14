#!/usr/bin/env bash
# Install opal at each commit into its own library (deps from /opt/renv46).
# Usage: bash install-libs.sh <sha> [<sha> ...]
set -euo pipefail
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
for sha in "$@"; do
  src=/home/user/wt/$sha
  [ -d "$src" ] || git -C /home/user/opal worktree add -q --detach "$src" "$sha"
  lib=/home/user/libs/$sha
  [ -f "$lib/opal/DESCRIPTION" ] && continue
  mkdir -p "$lib"
  # CI installs with R_KEEP_PKG_SOURCE=yes (setup-opal-env); match it.
  R_KEEP_PKG_SOURCE=yes R CMD INSTALL --no-docs --no-multiarch --library="$lib" "$src" > "$lib.install.log" 2>&1
  echo "installed $sha"
done
