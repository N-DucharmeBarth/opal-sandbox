# Review: design-doc (fork `design-doc` @ 4362037, base `upstream/dev` 02a0ad2)

Docs-only PR, reviewed as such: claims about current opal in `dev/DESIGN.md`
(esp. section 4), links and section references, the CONTRIBUTING and
copilot-instructions edits, `.Rbuildignore`, and the PR draft. The prose and
design choices of DESIGN.md were not reviewed. No R run.

**Counts: 0 blocking, 1 should-fix, 3 nits, 1 design question.**

## Blocking

None.

## Should-fix

1. **`dev/DESIGN.md:234`: "today's lag of zero or one step"** (section 5.4, spawning-to-settlement link L). Not verifiable
   against the code at the head: `R/dynamics.R:300-317` always computes the
   spawning biomass of year y+1 from the season-1 numbers and puts the
   recruits into age 1, season 1 of the same step. There is no lag argument
   or option (`grep -ri "\blag\b" R/` finds nothing). Verified. A reader
   planning L against "today's" behaviour will look for a lag that does not
   exist. Fix: say what today's code does (recruitment and spawning both at
   the start of season 1; one fixed relationship), or drop "zero or one
   step" if it refers to an intended preset option rather than current
   behaviour.

## Nits

1. **`.github/copilot-instructions.md:21-34` (Repo layout table)** lists only `dev/vignettes/`. `dev/` also holds the benchmark
   scripts and now `DESIGN.md`. Optional: widen the row to `dev/` ("benchmark
   and development scripts, `DESIGN.md`, `vignettes/`"). Verified.
2. **`.github/copilot-instructions.md:43` (reading order)**: the new `dev/DESIGN.md` entry is an indented
   sub-bullet under item 2 (CONTRIBUTING), so it renders as part of that item
   rather than as its own step. Renders correctly; a numbered step of its own
   (renumbering 3-N, or "2a") would read better. Verified (markdown).
3. **`.github/CONTRIBUTING.md:451`**: "Agents planning or reviewing work also check it against `dev/DESIGN.md`" — "it" is
   ambiguous (the conventions file? the work?). Suggest "Agents also check
   planned and reviewed work against `dev/DESIGN.md`". Verified.

## Design questions (area 5, DESIGN.md vs the added guidance)

1. DESIGN.md section 1 sends implementers to "sections 5 to 7" and planners to
   "2, 6 and 7", while copilot-instructions (reading order) says "sections 2, 6
   and 7" for both planning and implementing. Minor inconsistency; the project
   lead may want one wording. The "report as design questions, not blocking"
   rule and the section 2 principles (layering, readability, usability) are
   otherwise consistent between the two files (section 1 Review row vs the two
   new bullets).

## Checked and clean

* **Section 4 against code**: version 0.2.0 (`DESCRIPTION`); contract
  `opal_model_contract_v6` (`R/opal-fit.R:5`); one population vector over age
  by year and season (`R/dynamics.R:236-248`, `[n_year+1, n_season, n_age]`);
  catch removed at the start of each season through harvest rates solved from
  observed catch (`R/dynamics.R:257-282`, `F = catch / sum(sel*N*w)`, then
  `hrate = F*sel`, applied before survival); selectivity by integer code
  1/2/3 = logistic, double normal, double Richards (`R/selectivity.R:136-146`);
  growth by name `vonB`, `richards`, `cessation` (`R/growth.R:25`); CPUE, LF
  and WF likelihoods (`R/likelihoods.R`); `opal_obj`, `opal_fit`, `opal_mcmc`,
  `opal_project`, `opal_save`, `opal_read` all exported (`NAMESPACE`). "No sex
  or spatial partition": none in `R/`.
* Every backticked identifier in DESIGN.md that is not in the code
  (`opal_config()`, `opal_data()`, `opal_setup()`, `catch_method`, `get_*()`,
  verbs, `opal_model_contract_v7`, `dsem`, `growth_t`) is introduced as
  planned or removed; none is presented as existing. `growth_t` appears in
  the Decisions table only (not in `R/`; harmless).
* Golden Opakapaka test exists (`tests/testthat/test-golden-opaka.R`);
  quickstart, bundled models and simulation self-tests exist.
* **Links and sections**: `../dev/DESIGN.md` from `.github/` resolves; all 12
  contents anchors match headings; section numbers cited in CONTRIBUTING and
  copilot-instructions (2, 6, 7) match "2. Goals and scope" (design principles
  are in it), "6. Invariants", "7. Forward-compatibility checklist"; the
  CONTRIBUTING "numerical-change protocol" exists (`## Numerical changes`,
  line 409). No unclosed code fences; file ends with a newline; no joined
  bullets seen.
* **`.Rbuildignore`**: `^dev/DESIGN\.md$` matches only that file; `.github` is
  already ignored. Other `dev/*.R` scripts remain unignored (pre-existing, as
  the worker noted; not this PR's scope, though a `^dev$` rule would cover
  both).
* **PR draft**: file list, numerical impact (none) and NEWS (none) match the
  diff (4 files, +759/-2); the "two guidance bullets" and reading-order entry
  are present. Accurate.
* copilot-instructions still has no final newline (upstream state, unchanged).
