# #301 part B1, `301-object`: worker's brief

**Goal.** An `opal_obj` on the new engine can be set up, built, updated, saved and read. Exactly row B1 of section 8 in
`../301-object-workflow/design.md`, with sections 3, 4, 5 (after part A) and the rulings of section 11 that name B1. Nothing of B2, B3, C or D.

**Where.** Worktree `/home/user/opal-301b`, branch `301-object`, base `upstream/dev` 7e3bd0b7 (has #300, part A, #316, #409). #417 (PR 425) is open and
touches `R/engine-*.R` and ENGINE-SPEC 3.3: avoid those lines. Commit locally in small steps; push only `tmp-301-object` on the fork (`origin`). No other branch, no pull request.

**Read, in this order.** The design note and its review; opal's `dev/ENGINE-SPEC.md` (R2 to R9, sections 11 and 12), `dev/DESIGN.md` 5 to 7 and `CONTRIBUTING.md`;
`../301-object-workflow/spec-tests/README.md`; the row of #301 in `../../OPEN-ITEMS.md` (`random = character()` costs a second tape; an argument `purpose` rather than flags).

**Fixed.** The default stays `engine = "0.2.0"`, and with it everything behaves as today, to the last bit; the user has not decided when that changes: do not decide or ask.
Readability is a goal of its own (R51): short functions, one place per fact, plain comments.
Legacy fits (v6 objects, class `opal_fit`) are read and rebuilt as today; `rebuild_opal_object()` stays as it is.

**Tests.** The files `test-spec-301-*.R` were written by someone who does not know the code. Copy those of B1 (engine, object, update, save, gate, settings where they need no fit) with `helper-spec-301.R` into
`tests/testthat/`. Do not change an expected value to get a pass: when you think a test is wrong, leave it failing and write why in `notes.md`. Tests of later parts stay out of the branch and are listed.
Your own tests go in `test-object-v7.R` or beside the file they test. Each deliberate error of design section 9 that belongs to B1 must be noticed by a test: show it. Never skip or loosen a test.
New tests that read stored files: run them on R 4.5 too (`/opt/r45/bin/Rscript`).

**Must also be there.** The gate as one table with every exported function that takes an object; the scan test for direct reads of `$data`; the table of all readers in `notes.md`; measured cost of the hash (design 4).
Texts of ENGINE-SPEC and CONFIG-SPEC that B1 makes true or false, marked *(proposed)* where the user has not decided.

**Machine.** `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NOT_CRAN=true`; `Rscript --no-init-file`, started from `/tmp`; install into `/opt/lib301b` (new), never into `/opt/renv46`.
Another test suite uses three cores for about the next hour: one R process at a time until it is gone (`pgrep -f suite.sh`), then three. Keep commands near a minute, long ones in the background. Stop only what you started.
Commit messages and files name no model. Commit messages end with
`Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>` and `Claude-Session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa`.

**Give back** (files in this folder, not committed by you): `notes.md` (what you did, readers' table, doubts, what you did not do) and `pr-draft.md` (opal's template, NEWS entry in it). Then a report of at most 25 lines:
commits, test numbers of the files you ran, failing spec tests with the reason, questions that need a ruling. If the design does not work somewhere, stop at that point and say so rather than choosing silently.
