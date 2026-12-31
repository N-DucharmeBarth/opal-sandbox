# Rulings on the review of #361 with #373, 2026-12-31

## Part 1 (7cc164fc): nothing blocking; map, density and `simulate()` are right

| Finding | Ruling |
| --- | --- |
| 1 `opal_compare()` counts rows, not what the density counts | Fix on `deviation_terms`: a note when deviations are fixed in one fit only; none for one deviation per year against steps shared by year |
| 2 part 1 alone advises b = 1/m under the default preset | Both parts become **one** pull request (`tmp-361-bias-adjustment`), so that no state of `dev` gives the wrong advice; the user has many pull requests waiting |
| 3 merge with the names | Whoever is second; the names go first (frozen for Gemini). `.opal_rows_named()` and `.opal_profile_estimate()` look in `also`; tests of a year and of its steps by name in the three functions |
| Nits, two mistakes no test notices | Yes |
