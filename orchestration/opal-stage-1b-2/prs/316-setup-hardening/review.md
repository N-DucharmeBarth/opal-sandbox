# Review of #316 at 66853854 (2026-12-25) and rulings

Compared on both libraries: about 3,100 edited configurations and 242 edits of settings. No status changed; accepted ones have identical inputs; 1,860 single problems keep id, phase and text.

**Must fix**
1. `R/opal-structure.R:506`: the result of the `partitions` key check is dropped, so `resolvable` (:661) stays TRUE. One duplicated `partitions` row gives 17 problems (dev: 1).
2. `R/opal-structure.R:769-773`: names with size 0 are printed ("`versions` has 0 rows ..."): the same version three times with different forms; `partitions` with 3 sexes. `table(id)` loses the keys "" and "NaN" ("has NA rows"; dev: 2 rows).
3. `R/opal-structure.R:603`: `v$quantity == q` is NA for an NA quantity: one NA gives 8 problems (dev: 1). Use `%in%`.
4. `R/opal-structure.R:570, 808`: same for one NA in `timing$process` (5 problems; none says that `process` is NA). An unknown process ("zz") is not named either, as on dev.

**Should fix**
5. `R/opal-setup.R:775`: a new-engine-only model whose index is `use = FALSE` without term rows is refused, needlessly. *Ruling: limit the rule to the indices in use for these models; models for the 0.2.0 engine stay as they are (they need the rows).*
6. Tests: the fuzz property does not check the number of problems and has no `partitions` edit. All 114 pairs end in an error, none reaches an objective. 9 of 24 one-line mutations survive in the new tests: no `partitions_ok`, no `groups_known`, no `broken` for a wrong step, only the first wrong `outputs` target or month. Test at :1606 checks only the list; dropping weight from the rule passes.
   *Ruling: the fuzz test's property gains "a single edit gives no more problems than its class allows"; pairs must include harmless ones that reach an objective.*
7. PR text: a missing index term row moves from phase inputs to counts, with new text; an NA `tails`, `distribution`, `add_to_comp` or element index gives one problem, not two.

**Nits (taken)**
8. `R/opal-config.R:865`: of three grid settings, two missing, only the first is reported. Fractions, delays, shares: first wrong row per target. *Ruling: report the grid settings together; say the rest in CONFIG-SPEC 9.*
9. `test-opal-setup-fuzz.R:536`: the exemption `moved` is never used: remove it, and reach the issue's "stale step after a calendar change" by an edit that gets past the calendar check.
10. Unclassed on both: every `parameters$origin` NA; a non-ASCII group name with a newline. *Ruling: fix both here, they are the issue's last class.*

**The worker's open questions**
- Unused index with an estimated `index_extra_sd`: another pull request, it changes the free parameters. Orchestrator's list.
- Theta rows dropped: for the user (STATUS, question 4). Unchanged here.
- Missing versions seen only on the next run: accepted; say so in CONFIG-SPEC 9.
