# Brief: work the Gemini review into ENGINE-SPEC (#296)

Read `gemini-review.md` and `gemini-triage.md` here (all findings accepted; S3 to S7 and the sources of N2 are to be verified against the code or the paper before the text changes), `STATUS.md` from 2026-12-22 on (`../../STATUS.md`; many rules changed since your last work: R7, R29 to R31, R35, R54, R56, R57, section 14), and the spec as it is.

Checkout `/home/user/opal`: `git fetch origin upstream`, branch `tmp-296-gemini-fixes` from `origin/296-engine-spec` 14d5618c, rebased onto `upstream/dev` (#367 is merged). Push that branch only. `296-engine-spec` moves after the independent check; the orchestrator does that.

## Decided; write as decided

* Default preset with uncentred q: default catchability prior lognormal, SD 5 instead of 1.5, still proper (#365), because it is also a prior on B0 and every index adds one; #302 tests it on real models with several indices before it is final; legacy unchanged. In R38, 13.1, 13.2 (question removed), the CONFIG-SPEC 5.9 row of the precedence table, a row in DESIGN section 9, and DESIGN section 11's question on it. State the effect on B0 only as measured.
* The constant stays on both sides for the Dirichlet (user).
* Kim (2026) is correct (the user has the paper).

## Per finding

* **B1.** Densities of z and of the initial-age deviations before the walk in 4.2, with the reason in one sentence. A runnable test.
* **B2.** Reciprocal form. State where and by how much its values differ from the present form near the limit (table at eps 0.001 and 0.02), check R26 to R29 and R53 and every number that depends on the form (0.96, 1e-10 at 0.6, 0.02% and 0.2% at sharpness 50, 1e13), and repeat the tape measurement of R28 (`cap-form/`). Check positivity of numbers at an `hmax` of 1e13 and 1e200 and at sharpness 20.
* **B3.** Write Gemini's option A as the text (one rule under both presets: largest-remainder counts with `floor(n + 0.5)`, simulation from the proportions before the constant), marked open, with a row in 13.2 "project lead". Name the differences from 0.2.1 in the table of R49 and correct #309 and #312. Note the size of the change for the bundled models from the review, after repeating the counts.
* **B4.** Propose one rule for simulating Dirichlet data and refitting, with its limits. Measure at least: drawing with the constant in p, zeros raised to the smallest positive double, and on refit (i) the constant added again, (ii) not added; at a = 1e-8 and 1e-3, with and without empty tails pooled. Say when theta can be recovered and make that the condition of the #363 test. If two rules are equally defensible, say so; the orchestrator decides whether it goes to the user.
* **B5.** Say how the table of section 12 is sorted and add an execution order. Compare it with the dates in `../../README.md`; list the differences for the orchestrator, do not edit the README.
* **S1, S2.** Flat observation vectors marked once with `OBS()`, records with positions into them; full densities with constants; what "lean constants" in R9 are.
* **S3.** Check against `R/opal-sensitivity.R` and CONFIG-SPEC 7.2. A profile keeps the pinned parameter's column, density, prior and b, as a deviation held in a phase does; `init_from()` carries the b the fit used (#373, new issue in stage 1b, belongs with #361; add it to section 12 and to R35).
* **S4 to S7.** Verify, then the shortest text that makes two programmers build the same thing. Interfaces that are not decided are proposed (`*(proposed, #n)*`), not decided.
* **N1, N2, 3.1.** Add. For N2 check volume, pages and what each paper introduced (web search or a copy in opal's Rd files); say in your notes what you could not confirm.
* **Precedence table (section 1).** Drop the rows that `origin/config-spec-wave-3` (a12da3fa) makes unnecessary (sdreport cost, MCMC bounds, "10, item 9"); check its section 10 list against section 11 here.

Rules: plain English, short sentences, no new jargon; statistical correctness before speed (R55); credit borrowed code, equations and design ideas where used, original source and where found; the review itself is credited in `pr-draft.md` ("reviewed with Gemini"). Keep the document from growing more than it must: replace text rather than add. No NEWS edit. Never write to upstream.

Put runnable checks for B1, B2 and B4 in `gemini-fixes/` here, small enough to run in under a minute (tape measurement apart). Then update `pr-draft.md` (what changed, what is open), and write `gemini-fixes.md`: one line per finding: taken / taken differently / not taken, why, and the rule or line that changed.

Checks: `git diff --check`; the tests `opal-setup-catalogue` and `spec-338-rename`; every R-number cited exists and every rule has a test or an issue; `git merge-tree` clean against `upstream/dev`, `origin/config-spec-wave-3` and `origin/297-form-registry`.

Final reply, 20 lines or fewer: head SHA; findings not taken or taken differently; the B4 proposal and whether there is a real choice for the user; the new tape numbers; differences from the README order; what you could not verify.
