# `main-into-dev-0.2.4`: what goes back to dev

0.2.4 was made from `main`, so dev needs its version history and the few things the port found. The merge itself takes dev's side everywhere (`-s ours`), because the ported code was adapted to `main`. This list is what is then added on purpose, as commits on the local branch `mid-content` (/home/user/opal-mid), which is dev b7be73e9 plus PR 386 (d1969e0b). The orchestrator makes the merge after the release and moves these commits onto it.

## Code and help (worker)

Sources: `release/notes.md` (why `main` differs, and what was found), `release/review.md`, and `git diff upstream/dev origin/release-0.2.4`.

1. **Accepted checksums of `opal_model()`** (ac98f987, fcd9bf4d, f378c5d4) with `test-model-signature.R`. #297 merged since the last check: is dev's `opal_model()` still the text that was compared with 0.2.3? If not, compare objective, gradient and report again, as the review did, and state the new checksums (LF and CRLF).
2. **Legacy fits whose map fixes random deviations** (decision 4 in the notes). On dev, `opal_fit_object()`, `opal_fit_report()` and `update_opal_fit()` then fail or report other values when the stored `data` are not those of the object. Confirm it on dev; if so, bring `main`'s solution over with its warning (`opal_fit_object_not_rebuilt`), its tests and a CONFIG-SPEC row if dev lists such conditions.
3. **#369, texts of direct calls:** the multinomial as a way out says that tau is fixed in the map (`dev-t1.md`); "can help" for combining bins; the help sentence on giving `lf_switch` / `wf_switch` in the call. CONFIG-SPEC follows.
4. **Help sentences of c22a6dd3** that dev lacks: 1/m for shared deviations (`opal_check()`, `R/lambdas.R`, `R/opal-lifecycle.R`), `sigma_R` in penalised fits, sample sizes in `simulate()`. Not `tails` (PR 386 has it).
5. **Help of `opal_profile()` and `opal_mcmc()`**, one sentence: the penalty for infeasible catch adds the harvest rates of all fleets, also when they catch different ages, so it can set the lower limit of B0 (DESIGN section 9, #351). Check it in `R/model.R` first.
6. **Version 0.2.9000:** set it in DESCRIPTION in a commit of its own, then find what reacts to it: tests, stored and bundled fits (`R/opal-fit.R`, message on the saved version), workflows, benchmark baselines, the reference harness, pkgdown, renv. A user of dev must not see a new needless warning. Report what you find; fix what is small.
7. `_test-times.csv`: rows for the test files new since its last refresh (from 370, 372, 374, 382, 386 and this branch), measured the way CONTRIBUTING describes.

Not in it: anything from `main` that dev decided differently (decisions 1, 2, 3, 5 and 6 in the notes).

One commit per item, so that each can be dropped. No result changes.

## Texts (orchestrator)

DESIGN 8.2, 8.3, 9 and 11, CONTRIBUTING on versions, NEWS heading.
