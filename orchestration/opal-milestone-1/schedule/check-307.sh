#!/usr/bin/env bash
# Windows check of the reference harness (#307). Run by the user in Git Bash.
set -euo pipefail
RS=""
for d in "$(cygpath -u "${LOCALAPPDATA:-}")/Programs/R/R-4.6.2" "/c/Program Files/R/R-4.6.2"; do
  for b in bin bin/x64; do
    if [ -z "$RS" ] && [ -f "$d/$b/Rscript.exe" ]; then RS="$d/$b/Rscript.exe"; fi
  done
done
if [ -z "$RS" ]; then
  echo "R 4.6.2 was not found. Run R.home(\"bin\") in R and send the result."; exit 1
fi
echo "Using $RS"
cd ~
[ -d opal-307-check ] || git clone --branch 307-reference-harness https://github.com/N-DucharmeBarth/opal opal-307-check
cd opal-307-check
git fetch -q origin 307-reference-harness && git merge -q --ff-only FETCH_HEAD
echo "Testing $(git log --oneline -1)"
"$RS" --no-init-file dev/install-reference-library.R ../opal-307-check-lib
export OPAL_REFERENCE_LIBRARY="$(cygpath -m ~/opal-307-check-lib)" NOT_CRAN=true
"$RS" --no-init-file -e "testthat::test_local(filter = '^reference')"
echo "Finished: 0 failures and 3 skips are expected above."
