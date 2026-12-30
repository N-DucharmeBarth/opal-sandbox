# Scripts of the #379 review

As run in the review container; paths (`/tmp/w`, `/tmp/lib*`, `/home/user/opal`) are not adapted.

| File | What it does |
| --- | --- |
| `mut9.py`, `mutA.py`, `mutB.py` | copy opal and apply one deliberate break per copy (fix checks 2 and 3) |
| `m9.sh` | runs the #379 test files on one broken copy and prints which fail |
| `sf.sh` | runs one test file and lists its warnings |
| `mem.R` | `io_yft_setup` memory, dev against head, three alternating rounds |
| `h.R`, `run.sh` | small model and helpers that the R scripts source; how to start them |
| `p1.R` to `p3.R` | the review's findings on their inputs, running each printed call |
| `v1.R` | objectives to compare between dev and head |
| `o1.R`, `o2.R`, `r1.R` | `init_from()` round trips, a fit made before the change, kept adjustments |
| `g2.R`, `g5.R` | the tests proposed in fix check 3 |

`base.rds` (a fit of the small model that several scripts read) is not kept: `saveRDS(list(cfg, cfg0, f))` from `h.R`'s `base()` and `fitit()`.
