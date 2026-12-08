## What this changes

Release preparation for opal 0.2.0: `DESCRIPTION` version 0.1.5 -> 0.2.0, and a
new top section `# opal 0.2.0` in `NEWS.md` (summary for users coming from
0.1.1, with the breaking scientific contract v5 -> v6 change first; #199's
entry; a pointer to the detailed 0.1.2-0.1.5 entries, which stay as history).
No other change.

## Numerical impact

None: version number and NEWS text only.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (n/a, no output change)
- [x] Backward compatibility considered, and any breaking change documented (contract v6 since 0.1.3, restated in NEWS)
- [x] Roxygen documentation regenerated if signatures changed (n/a; `document()` gives no diff)
