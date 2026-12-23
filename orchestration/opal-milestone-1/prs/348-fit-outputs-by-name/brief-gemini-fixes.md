# Brief: fixes of #348 after the Gemini review

Repository: opal, fork `N-DucharmeBarth/opal`. Start from `tmp-348-review-fixes` (a2352e67); push to a **new** branch `tmp-348-gemini-fixes`. Do not move any other branch, never write to upstream.

Read, on sandbox branch `claude/opal-milestone-1-orchestrator`: `CLAUDE.md` (R set-up), and in `orchestration/opal-milestone-1/prs/348-fit-outputs-by-name/`: `triage.md` (**the task: rulings 32 to 39 and every "Accept"**), `design-accepted.md` (rulings 1 to 31 stay in force), `gemini-review.md` (inputs that reproduce each finding).

- Reproduce each finding first, then fix it, with a test that fails before the fix. If a finding does not reproduce, say so and leave the code.
- No estimate, objective, gradient or stored value changes. Existing assertions change only where a ruling says so; list each one.
- Smallest change that does it. Comments are short and for a reader who is an assessment scientist. Update help and CONFIG-SPEC where behaviour changes, then `devtools::document()`.
- `R/opal-forms.R`: do not touch it (#297 is changing it).
- #297 merges first; the rebase comes later and is not part of this job.
- Run the affected test files, then the whole suite in parallel parts (each part under 10 minutes; check that the parts cover every file). Report counts, not "passed".
- If a ruling proves wrong or two conflict, stop on that point, do the rest, and report it.
- Commit trailer as in your session's instructions; no model names in anything pushed.

One final message to the parent session: head SHA, a line per finding (fixed how, which test), changed assertions, test counts, times of the two slow files before and after, open points.
