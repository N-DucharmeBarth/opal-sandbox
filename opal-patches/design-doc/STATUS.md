# opal design document: status

Orchestrator: session_01DnfY2GNPCVuE5LwauCmzan (this branch, `claude/opal-design-doc-orchestrator`).
Brief: `README.md`. Base: upstream `dev` = `main` = `02a0ad2`; fork `dev` = `02a0ad2` (checked 2026-12-09).

| Item | Branch / where | State |
| --- | --- | --- |
| opal PR: `dev/DESIGN.md` + CONTRIBUTING, copilot-instructions, .Rbuildignore | fork `design-doc` (no issue) | #230 merged into dev (`3d82735`) |
| Pre-PR review | reviewer session_01DnfY2JY2SLYih3edcBS9ke (Sonnet), sandbox `claude/opal-design-doc-review` | done on `4362037`: 0 blocking, 1 should-fix (verified), 3 nits, 1 design question; user approved 3 text fixes; amended to `aa97a89` |
| Sandbox workflow (ORCHESTRATION.md §4a, CLAUDE.md) | this branch | done |
| Target `main` | joint docs-only `dev` -> `main` (design-doc + #228 PR from `228-readme-vignettes-0.2.0` @ `cf3457d`); this orchestrator owns the draft (agreed with #228 orchestrator) | #231 merged: main = dev = `34e7515` |
| Devlog entry | `devlog/nico/2026-12-09-opal-design-doc.md` on sandbox `main` | done |

## Decisions
* Branch `design-doc` (no opal issue for it). Worker and reviewer on Sonnet (docs PR).
* No NEWS entry: `dev/DESIGN.md` is developer documentation excluded from the build.
* DESIGN.md line 547 bullet join fixed here first; `dev/DESIGN.md` must be byte-identical to `opal-patches/design-doc/DESIGN.md`.

## Log
* 2026-12-09: fork attached, `/home/user/opal` set up, patch applies to `02a0ad2`; line 547 fixed in sandbox copy.
* 2026-12-09: worker started; ORCHESTRATION.md §4a + checklist, worker and reviewer prompts, CLAUDE.md pointer written.
* 2026-12-09: #228 orchestrator agreed: I draft the joint dev -> main; it sends the #228 PR number and merge.
* 2026-12-09: worker reported: fork `design-doc` @ `4362037` (base `02a0ad2`), DESIGN.md identical to sandbox copy; notes/draft on `claude/opal-design-doc-worker` @ `97478c8`. Reviewer started.
* 2026-12-09: review (`claude/opal-design-doc-review`): verified should-fix DESIGN.md:234 "today's lag of zero or one step": R/dynamics.R:314 has one fixed timing (recruits at start of year y+1 from SSB at start of y+1), no lag option. Design question: §1 says implementers read 5-7, copilot-instructions says 2, 6, 7 for planning or implementing. Nit: CONTRIBUTING:451 "check it against" (it = conventions file). Nits skipped: dev/ row in layout table, sub-bullet in reading order. Asked user which text fixes to apply (user's prose).
* 2026-12-09: user chose all 3 fixes and PR into dev + joint docs-only dev -> main. Fixes amended by orchestrator, fork `design-doc` @ `aa97a89`. Open-PR command sent to user. Next: user opens PR (+ Copilot review); after it and #228 merge, write joint dev -> main draft.
* 2026-12-09: #228 is upstream PR #229 (cf3457d into dev), checks green, awaiting user merge.
* 2026-12-09: #229 merged, upstream dev = a40d077 (fork dev ff'd by #228 orchestrator). design-doc merges cleanly with it (no shared files); no rebase.
* 2026-12-09: user opened #230. pkgdown failed in phased-estimation.qmd [random] (opal_build with random = "rdev_y": "Initial objective or gradient is not finite"). #230 touches no R or vignette code, and the same vignette rendered green on #229 a few minutes earlier, so treated as runner-dependent (suspect #200-type BLAS issue in the Laplace path). Asked user to re-run failed jobs; if it fails again, issue draft.
* 2026-12-09: re-run passed the render (phased-estimation failure was runner-dependent, not #230) but dev/check-site-links.py failed: pkgdown renders .github/CONTRIBUTING.md and copilot-instructions.md into the site, so ../dev/DESIGN.md had no target. Fixed in `1fe49d3` (absolute URL to blob/dev/dev/DESIGN.md; the checker skips absolute URLs). Lesson: links from .github/*.md to non-site files must be absolute.
* 2026-12-09: #230 merged (dev = 3d82735). Fork dev synced to 3d82735. dev -> main diff = #229 + #230 only (10 files, docs). Draft: dev-to-main-draft.md; command sent to user.
* 2026-12-09: user opened #231 (dev -> main). Ran the dev fast-forward before merging #231: refused (422, would move dev back to 02a0ad2); nothing changed. Re-run after #231 merges.
* 2026-12-09: #231 merged (main = 34e7515); dev fast-forwarded by user via gh api (two early attempts refused before the merge, harmless); fork dev synced to 34e7515. Worker and reviewer archived. Devlog entry pushed. Done.
