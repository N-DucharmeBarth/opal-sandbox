#!/usr/bin/env bash
# Fast R set-up: download the prebuilt /opt/renv46 from a release of this
# repository (tag r-env-<date>-<hash of r-env-recipe.txt>), verify its
# checksum, unpack it and run check-r-env.sh. Any failure falls back to the
# full build, install-r-opal.sh (about 40 min). The release is built by
# .github/workflows/r-env-release.yaml. Needs `gh` (public repo, no login
# needed through the session proxy) and root or write access to /opt.
set -uo pipefail

PREFIX=${PREFIX:-/opt/renv46}
REPO=${R_ENV_REPO:-N-DucharmeBarth/opal-sandbox}
TMP=$(mktemp -d "${TMPDIR:-/tmp}/r-env-fast.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
# Run from a private copy of shared/setup: a checkout or branch switch in the
# repository while this runs (it is usually started in the background) must
# not remove the check or the full-build scripts from under it.
SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
HERE="$TMP/setup"
cp -R "$SRC" "$HERE" || { echo "fast install: cannot copy $SRC" >&2; exit 1; }

# The full build runs as a child (not exec), so the EXIT trap still removes
# $TMP; the download is deleted first to free the disk the build needs.
full_build() {
  echo "fast install: $1; running the full build" >&2
  find "$TMP" -mindepth 1 -maxdepth 1 ! -name setup -exec rm -rf {} +
  bash "$HERE/install-r-opal.sh"; status=$?
  [ "$status" -eq 0 ] && [ -n "${hash:-}" ] && [ -z "${override:-}" ] && echo "$hash" > "$PREFIX/.r-env-recipe"
  exit "$status"
}

# The recipe must agree with the build script, else the hash is not trustworthy
override=""
ref=$(sed -n 's/^OPAL_REF=//p' "$HERE/r-env-recipe.txt")
hash=$(sha256sum "$HERE/r-env-recipe.txt" | cut -c1-8)
grep -q "OPAL_REF:-$ref" "$HERE/install-r-opal.sh" || { override=1; full_build "r-env-recipe.txt and install-r-opal.sh disagree on OPAL_REF"; }
# An exported OPAL_REF other than the recipe's asks for another opal: build it
if [ -n "${OPAL_REF:-}" ] && [ "$OPAL_REF" != "$ref" ]; then
  override=1; full_build "OPAL_REF=$OPAL_REF differs from the recipe's $ref"
fi
[ "$PREFIX" = /opt/renv46 ] || full_build "prebuilt environment only works at /opt/renv46"

# Reuse an existing prefix only if it was installed from this recipe and works
if [ "$(cat "$PREFIX/.r-env-recipe" 2>/dev/null)" = "$hash" ] && [ -x "$PREFIX/bin/R" ] \
   && "$HERE/check-r-env.sh" "$PREFIX" >/dev/null 2>&1; then
  echo "$PREFIX already holds recipe $hash and works; nothing to do."; exit 0
fi

command -v gh >/dev/null || full_build "gh not found"
rel=$(gh api "repos/$REPO/releases?per_page=100" --jq \
  "[.[] | select(.tag_name | test(\"^r-env-[0-9]{8}-$hash\$\"))][0] | [.tag_name, (.assets[] | select(.name==\"renv46.tar.zst\") | .id), (.assets[] | select(.name==\"renv46.tar.zst.sha256\") | .id)] | @tsv" 2>/dev/null) \
  || full_build "no release for recipe hash $hash"
read -r tag tar_id sum_id <<<"$rel"
[ -n "${tar_id:-}" ] && [ -n "${sum_id:-}" ] || full_build "release for recipe hash $hash has no assets"
echo "fast install: release $tag"

dl() { gh api -H "Accept: application/octet-stream" "repos/$REPO/releases/assets/$1" > "$2"; }
dl "$sum_id" "$TMP/renv46.tar.zst.sha256" || full_build "checksum download failed"
dl "$tar_id" "$TMP/renv46.tar.zst" || full_build "tarball download failed"
(cd "$TMP" && sha256sum -c renv46.tar.zst.sha256) || full_build "checksum mismatch"

if ! command -v zstd >/dev/null; then   # zstd from conda-forge, as the full build gets micromamba
  curl -fsSL -o "$TMP/mm.tar.bz2" https://conda.anaconda.org/conda-forge/linux-64/micromamba-2.3.3-0.tar.bz2 \
    && mkdir "$TMP/mm" && tar -xjf "$TMP/mm.tar.bz2" -C "$TMP/mm" \
    && MAMBA_ROOT_PREFIX="$TMP/mamba" "$TMP/mm/bin/micromamba" create -y -q -p "$TMP/zstd" -c conda-forge zstd \
    || full_build "could not get zstd"
  export PATH="$TMP/zstd/bin:$PATH"
fi

[ -e "$PREFIX" ] && { rm -rf "$PREFIX.old"; mv "$PREFIX" "$PREFIX.old"; }
mkdir -p "$(dirname "$PREFIX")"
if ! zstd -dc "$TMP/renv46.tar.zst" | tar -C "$(dirname "$PREFIX")" -xf - || ! "$HERE/check-r-env.sh" "$PREFIX"; then
  rm -rf "$PREFIX"; [ -e "$PREFIX.old" ] && mv "$PREFIX.old" "$PREFIX"
  full_build "unpack or check failed"
fi
rm -rf "$PREFIX.old"
echo "$hash" > "$PREFIX/.r-env-recipe"
cat <<MSG

Done ($tag). In each new shell:
  export PATH=$PREFIX/bin:\$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
  export QUARTO_SHARE_PATH=$PREFIX/share/quarto QUARTO_DENO=$PREFIX/bin/deno \\
         QUARTO_ESBUILD=$PREFIX/bin/esbuild QUARTO_DART_SASS=$PREFIX/bin/sass \\
         QUARTO_PANDOC=$PREFIX/bin/pandoc QUARTO_TYPST=$PREFIX/bin/typst
MSG
