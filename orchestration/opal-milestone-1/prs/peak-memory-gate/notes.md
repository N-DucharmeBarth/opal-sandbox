# The peak-memory gate of `io_yft_setup` (PR 383, 2026-12-23)

CI's timing A/B failed: peak RSS 190 MB against 160 (+18.4%, limit 10%). It is noise of the measure.

* **CI, 7 rounds.** Base 160, 160, 165, 160, 160, 166, 165 MB; head 167, 220, 190, 220, 161, 167, 220. Half of the head's runs equal the base's. In PR 375, base **and** head were 221 and 222 MB.
* **Same machine here** (`measure-setup-memory.R`; base `dev` 8e71f5f1, head its merge with e52c3cc4). A few MB of extra objects before the call, which only shifts when R collects garbage, move the peak RSS of either version between 142 and 199 MiB, in no order. R's largest heap is the same: 424 / 425 / 444 / 463 / 467 MB, equal in both versions at every setting.
* **With small heap growth** (`R_GC_MEM_GROW=0`): peak 117 and 140 MiB for the base, 109 and 139 for the head; largest heap 400 and 427 / 400 and 426.

So the pull request needs no more memory. RSS has two levels that depend on where the last collections fall.

**Proposal for the gate** (small PR, before or with #348): for the cases that run R code only, gate the largest R heap (`gc(reset = TRUE)` before, column "max used" after), which repeats to 1 MB, and report RSS without gating it. RSS stays gated where native memory matters (`MakeADFun`, fits).

**Second CI run of PR 383** (after the label): 189.8 against 160.1 MB, +18.5%. So on that runner type the shift repeats: the new code moves the collections to the higher level more often. It is a repeatable shift in timing, not a random one; the memory that R holds is still the same (above).
