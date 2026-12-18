# opal milestone 1: brief (from the design-doc orchestrator)

Requested by the user on 2026-12-10: identify and create opal's first GitHub
milestone on `N-DucharmeBarth-NOAA/opal`, with its supporting issues, and
help with project management while the user works through the design
document.

## State

* opal `main` = `dev` = `34e7515` (0.2.0 plus docs). `dev/DESIGN.md` is in
  both (merged in #230, released to `main` in #231). The sandbox copy
  `opal-patches/design-doc/DESIGN.md` is identical.
* The design document's roadmap is §8: stages (§8.1), requirements outside
  the stages (§8.2), schedule (§8.3, with a committed work plan and a
  proposed, not yet agreed, sequencing). §11 lists open questions, several of
  which must be settled before stage 1a starts (e.g. the partition axis and
  v7 contract reservations: §8.3's "December: agree the configuration
  contract").
* No session can write upstream (CLAUDE.md): not milestones, issues, labels
  or comments. Everything is drafted here; the user creates it with
  paste-ready commands.

## Task

1. **Inventory (read only).** Open upstream issues, existing milestones and
   labels. A session can read upstream with `gh api` only if it was started
   with upstream as its `source_url` (ORCHESTRATION.md §3), so either start
   one reader (`Worker: opal milestone 1; upstream inventory`, haiku,
   `source_url` https://github.com/N-DucharmeBarth-NOAA/opal, one message
   back with a fixed table: number, title, labels, milestone, last update,
   one-line summary) or ask the user to paste
   `gh issue list --repo N-DucharmeBarth-NOAA/opal --state open --limit 200 --json number,title,labels,milestone,updatedAt`
   and `gh api repos/N-DucharmeBarth-NOAA/opal/milestones`. Prefer the
   reader; use the paste if it fails.
2. **Proposal, one message to the user.** Two or three candidate first
   milestones derived from DESIGN.md §8 and §11, each with scope (which
   stage items and §8.2 requirements), due date tied to §8.3, the open
   questions it must settle first, and which existing issues it would absorb
   or leave. Recommend one. A likely candidate is "configuration contract and
   stage 1a" (December to February), with the §11 decisions it needs as its
   first issues; the user decides. Ask any other decisions in the same
   message (labels, granularity, whether decisions are issues or
   Discussions).
3. **Drafts**, after the user's choice:
   * `milestone-draft.md`: title, description, due date.
   * `issue-draft-<nn>-<slug>.md`, one per new issue: title; context with
     DESIGN.md section references; scope; acceptance criteria (the §8.1 key
     tests where they apply); dependencies (by draft number, later by issue
     number); a design note against §2, 6, 7 (ORCHESTRATION.md §4a); labels.
     Decision issues state the options and the design document's proposal.
   * Existing issues to add to the milestone, and any to close or relabel,
     with one-line reasons.
   * In this README (or `plan.md`): order, dependencies and which issues are
     ready for a worker first.
4. **Commands for the user**, paste-ready, needing no editing (CLAUDE.md
   "Common to both"): create the milestone
   (`gh api repos/N-DucharmeBarth-NOAA/opal/milestones -f title=... -f due_on=...T08:00:00Z -f description=...`),
   create each issue with its body fetched from this branch
   (`gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-....md?ref=<branch>" > /tmp/i.md && gh issue create --repo N-DucharmeBarth-NOAA/opal --title "..." --body-file /tmp/i.md --milestone "..." --label ...`),
   labels that do not exist yet first, then assign existing issues. Remind
   the user of `unset GITHUB_TOKEN && gh auth login` in a Codespace. After
   creation, the user pastes the issue numbers; record them in `STATUS.md`
   and fill cross-references (dependencies) in a second, short command set
   only if needed.
5. **Ongoing project management**: `STATUS.md` is the milestone tracker (one
   row per issue: number, state, depends on, ready for a worker, design
   note). When the user asks, propose the next ready issues and their worker
   plans (ORCHESTRATION.md); implementation waves are separate jobs.
6. Devlog entry at the end (`devlog/nico/`), pushed to sandbox `main` as
   CLAUDE.md permits; sandbox PR for this branch when the user asks.

Keep turns and messages few; write to the user only when they have
something to do or decide. Session titles follow ORCHESTRATION.md §1
(`Orchestrator: opal milestone 1`, `Worker: opal milestone 1; <task>`).

## User rule (2026-12-10)
Workers are autonomous: every permission or request (approvals, user
actions, decisions) goes through the orchestrator, never a prompt left
waiting in a worker session. Create workers with `extra_allowed_tools`
covering what they need (ORCHESTRATION.md "Worker prompt").

## Plan (user decisions 2026-12-10: milestone A; decisions as issues with
label `decision`; labels `decision` and `stage: 1a`; one issue per PR;
#220-#227 in a separate "0.2.1 maintenance" milestone; extra index SD and
weight-composition parity deferred)

Drafts: `milestone-draft.md`, `issue-draft-01`..`14`; created by
`create-milestone-1.sh` (keys D1-D4, W0-W9; `{{KEY}}` placeholders are
filled with issue numbers in a second pass).

| Key | Draft | Depends on | Who |
|---|---|---|---|
| D1 partition axis | 01 | - | user (project lead) |
| D2 v7 reservations | 02 | D1 | user |
| D3 calendar defaults | 03 | - | user |
| D4 Baranov scope | 04 | - | user (with the work-plan funder) |
| W0 1a specification | 05 | D1-D3 (draft can start on the proposals) | worker, large model, docs PR |
| W1 opal_data() | 06 | W0 | worker |
| W2 calendar, opal_config() | 07 | W1 | worker |
| W3 parameters, likelihood tables | 08 | W2 | worker |
| W4 structure tables | 09 | W2 | worker |
| W5 legacy preset, adapter | 10 | W3, W4 | worker |
| W6 opal_setup() | 11 | W5 | worker |
| W7 verbs | 12 | W3, W4 (W6 for messages) | worker |
| W8 string option names | 13 | W0, W4 | worker |
| W10 data-driven defaults | 15 | W3, W4 (W1, W6, W11) | worker, large model |
| W11 IO yellowfin long tables | 16 | W1 | worker, smaller model |
| W9 IO yellowfin vignette | 14 | W5, W6, W7, W10, W11 | worker |

Order: D1-D4 (user) -> W0 -> W1 -> {W2, W11} -> {W3, W4} -> {W5, W10} -> {W6, W7, W8} -> W9.
(2026-12-10: user added the IO yellowfin vignette as the milestone deliverable, with W10 and W11.)
At most two workers at a time (ORCHESTRATION.md §8). First ready: the
decisions for the user, and W0 (can be drafted on the design document's
proposals while D1-D3 are open, then updated).

W1-W8 touch new files mostly; W3/W4/W8 overlap in the table schemas, so
merge in the order above. No contract bump in 1a (engine unchanged).

## Lesson (2026-12-10): approval prompts from relayed external text
The #232 reader's `send_message` was held by the session service for the
user's approval ("This connector call requires your approval"), because the
message quoted an upstream issue body verbatim. `extra_allowed_tools` cannot
pre-approve that hold, and the orchestrator cannot answer it. Rule for this
job's workers: messages to the orchestrator never quote external text
(issue or PR bodies, comments, logs). Put such text in the session's final
reply or in a file, and send only a short pointer ("done; result in the
final reply / at <path>"); the orchestrator reads it with `list_events` or
from the branch.

## Kickoff for the next orchestrator (wave 1)
Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, this README,
`STATUS.md`, `decisions-summary.md` and opal's `dev/CONFIG-SPEC.md` (merged
in #251) and `dev/DESIGN.md` (#250). First: fast-forward the fork's `dev`
to upstream (`git push origin upstream/dev:refs/heads/dev`). Then start the
worker for #238 (`opal_data()`, branch `238-opal-data`, large model) with
ORCHESTRATION.md's worker prompt, the issue draft `issue-draft-06-opal-data.md`
and the spec; then #239 and #247 together when #238 has merged. At most two
workers; pre-PR review on every PR; worker messages never quote external
text; every approval through the orchestrator; Project board card moves via
`Orchestrator: opal project board`. End of wave: DESIGN.md §11 additions
(new-engine default spawning fraction, stage 7; fishery-term selectivity,
stage 5) proposed to the user.

## Wave 1 additions (2026-12-11, user)
* W12 (#255) named units (`issue-draft-17-named-units.md`): unit names in the data tables, spec §3 and §9.1 (incl. #238's added ids); depends on #238; before #240 and #247. Large model.
* W13 (#256) `plot.opal_data()` (`issue-draft-18-plot-opal-data.md`): depends on #238. Smaller model.
* Wave 1 order: #238 -> {#239, W12} -> {#247, W13}; at most two workers.
* Wave 1 scope (user, 2026-12-11): wave 1 ends when #253 (#238) has merged and #255 and #256 are closed. #239 and #247 go to a new orchestrator (wave 2). End of wave 1: devlog entry, DESIGN.md §11 proposals (new-engine default spawning fraction, stage 7; fishery-term selectivity, stage 5; plus any from the #238 reviews), and a wave 2 kickoff section here with the open follow-ups (December-January seasons for #239; spec items from #238's reviews).

## Kickoff for the next orchestrator (wave 2)
Wave 1 merged #254 (#238 `opal_data()`), #257 (#256 `plot.opal_data()`) and
#258 (#255 named units, `opal_units()`, CONFIG-SPEC sync); upstream `dev`
323ad5f. Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (§3a), this
README, `STATUS.md`, `decisions-summary.md`, opal's `dev/CONFIG-SPEC.md`
and `dev/DESIGN.md` §5-8, and the wave 1 devlog entry
(`devlog/nico/2026-12-11-opal-milestone-1-wave-1.md`). First check the
fork's `dev` equals upstream `dev`. Next ready: #239 (calendar and
`opal_config()`, large model) and #247 (IO yellowfin long tables, smaller
model), together (at most two workers). Then #240 and #241.

Carry into the #239 / #247 worker prompts:
* Model units (#255): `length_units` "cm", `mass_units` "kg",
  `count_units` "1000s" are global settings taking named units only
  (CONFIG-SPEC §5.2); #239 holds them; conversion helpers
  `.opal_unit_to_biomass()` / `.opal_biomass_unit_name()` exist for #243.
* Catch units are required in `opal_data()` (`data_units_missing`).
* Open rule for #239: seasons whose months cross the year end (e.g. 12, 1,
  2): which calendar/model year they belong to, and their midpoint, with
  `year_start_month`. `plot.opal_data()` uses a provisional rule (December
  as month 0 of the row's year, only for one circular run) and the catch
  plot sums by the row's year: align both with #239's rule.
* Data bins versus model bins: samples carry their own bins (generalised
  size compositions); how setup maps them onto the model's length
  structure (opal's rebin and composition-scheme code) needs planning for
  #241/#243.
* #247: give `io_yft_obs` named units (catch in t or 1000s as the case
  study has them; `bin_units` "cm"), and check `plot()` on it.
* Follow-ups from wave 1 reviews (STATUS.md log, 2026-12-11): fleets kept
  with no data after empty samples are dropped (does #239 warn?), setup
  validation collecting messages (#243), comp `sex` closed set until
  partitions, per-sex normalisation and area facets in plots, a per-table
  registry for future data kinds, tag counts in individuals.
* Users review PRs with an outside model as well (the user pastes the
  review); keep the pre-PR review; route fixes through the worker.

## Wave 2 carry-overs for #248 (IO yellowfin vignette; user, 2026-12-12)
* `io_yft_obs` keeps SS3's true last length bins (195-198, 198+). The
  vignette's main path relabels them in one visible data-preparation line to
  195-200 and 200-205 (how the C2 fit read them, explained in a sentence) and
  reproduces C2 exactly. A second, short section uses the data unchanged: the
  default 5 cm grid, the rebinning message for the 198 edge, and a comparison
  with C2 (close, not identical; the difference shown and explained).
* The llcpue size compositions' first bin is SS3's -30 (accumulate below
  30 cm): the vignette uses `tails = "accumulate"` and says why; its plus bin
  160-205 has a 45 cm width in plots.
* In stage 1a quarterly observations are evaluated at f = 0 (stage 6 moves
  them to the quarter midpoint); say so where timing is discussed.

## Kickoff for the next orchestrator (wave 3)
Wave 2 merged #262 (#247 `io_yft_obs`), #263 (#239 calendar and
`opal_config()`), #264 (#240 parameters and likelihood tables) and #268 (#241
structure tables, model length grid, composition mapping); upstream `dev`
3467c8d. Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (§3a), this README
(wave 2 carry-overs above), `STATUS.md`, `decisions-summary.md`,
`gap-routing.md` (accepted gap-review items by issue), the wave 2 devlog entry,
and opal's `dev/CONFIG-SPEC.md` and `dev/DESIGN.md` §5-8, 11. First check the
fork's `dev` equals upstream `dev`.

Next ready (all depend on #240 and #241, merged): #242 legacy preset and
adapter (large model), #244 verbs (large model; scope extended by the user's
comment on #244: `form()`, a parameter-values verb, a settings verb and getter,
`weights()`/`priors()` additions, `summary()`), #246 data-driven defaults
(large model; gap-routing items A2, A15, M1, M2). Then #243 (setup; after
#242) and #245 (string names), then #248 (vignette). At most two workers.

Carry into the worker prompts:
* Each item of `gap-routing.md` for that issue, and the hand-offs recorded in
  STATUS.md (2026-12-12 #241 lines: #243 wires `.opal_composition_mapping()`,
  tail pooling, `.opal_check_structure()`, `setup_bins_grid_short`; #246 writes
  the grid from growth and biology `version_map` rows with target NA; #242
  writes `len_bin_*`/`weight_bin_*` and decides the origin of #239/#240 rows
  under `preset = "legacy"`).
* Coordinate with the 0.2.1 maintenance orchestrator before #243 starts
  (composition-scheme files, #221) and on `R/opal-object.R` (#267).
* This session's `gh api` cannot read upstream: use a haiku reader started
  with upstream as `source_url` for PR reviews and CI; the CCR
  `review_threads` REST route shows whether review threads are resolved.
* pkgdown CI can fail intermittently on the phased-estimation article's
  random-effects chunk until maintenance PR #271 (#267) merges: re-run.
* The user reviews PRs with Copilot (on GitHub) and Gemini (local, with the
  prompt files in `prs/<branch>/gemini-review-prompt.md`).
* From the 0.2.1 job (2026-12-13; posted as #281 in milestone "Stage 1b: new engine"; 1a reserves it, gap-routing R1; 0.2.1 released, tag v0.2.1 on main e02006d, dev 3efc6f8):
  phased fits with random effects, the user's option 1 (issue draft
  `orchestration/opal-0.2.1-maintenance/issue-draft-phased-random-effects.md`
  on branch `claude/opal-0.2.1-maintenance-orchestrator`; the user posts it):
  random effects free in earlier phases as penalised fixed effects with their
  hyperparameters held, random effects (Laplace) in the last phase with the
  inner start from phase K-1; refits start from the configured random effects.
  Option 2 (Laplace in every phase) is the recorded alternative. Touches
  R/opal-phases.R and the phased-estimation article; plan before stage 5 (or in
  1b). Check that #240's `phases` table and #243's phase validation allow
  random-effect parameters in earlier phases under this rule.
* DESIGN.md proposals for the end of wave 3: a §9 row for the phased
  random-effects rule above (§6/§7 phases), and a note that refits skip the
  random-effect start check (#267), which runs only when an unfitted object is
  first built.
* 0.2.1 job closed (2026-12-13): read `orchestration/opal-0.2.1-maintenance/handoff-milestone-1.md`
  (copied to this branch) before wave 3. Branch workers from `dev` 3efc6f8 or
  later; keep the 0.2.1 behaviours it lists (random-effect start check only
  for unfitted objects; refits start from configured random effects;
  makeadfun_args restrictions; cessation SD defaults; pooled end-bin edges;
  `rebin_matrix()` unchanged). Milestone "0.2.2 maintenance" (#270, #274,
  #279) overlaps R/opal-object.R and opal-fit.R: sequence with wave 3.

## Wave 3 plan (user, 2026-12-13)
* Start #242 (legacy preset and adapter) and #244 (verbs, with the user's scope
  comment on #244) at once, both Opus, from upstream `dev` 3efc6f8 or later.
* One extra maintenance worker run by this orchestrator for milestone
  "0.2.2 maintenance": #274 first (runner-dependent Newton dropout in the
  start check; flaky CI), then #279, then #270, one PR each, sequentially; all
  merged before #243 starts (both touch R/opal-object.R / R/opal-fit.R). Read
  the issues with a haiku reader first. Opus for code. Up to three PRs open at
  once (user accepted).
* Then #246, #243, #245, #248 as in the kickoff above.

## Milestone 1 close: case-study replication (user, 2026-12-14; gates the milestone close, user 2026-12-16; issue draft 23)
Once milestone 1 has merged (#242-#248), check the new interface on every opal case study in this sandbox (case-studies/io-yft, epo-bet, npo-swo, swpo-alb, and the simulations that fit opal models): rebuild each stored fit through the new interface (opal_from_legacy() and the legacy preset, and where practical a configuration written with the verbs) and show it replicates the previous runs (objective, gradient, estimates and derived series identical, or within stated tolerance with the reason). One worker per case study; plan written at the end of milestone 1.

## End-of-wave 3 DESIGN.md proposals (collected)
* §9 row: phased fits with random effects, the user's option 1 (#281); refits skip the random-effect start check (#267), which runs only when an unfitted object is first built.
* Runtime cache bounded by count, not size (#270 review D1); revisit for larger random-effect models.
* **Form registry (user, 2026-12-14).** One registry entry per functional form (quantity, form name, parameter names and number of slots, defaults, estimated slots, bounds, engine function or code, stage it runs from, options it needs) read by the verbs (#244), setup's stage checks (#243), the legacy adapter (#242), the data-driven defaults (#246) and the docs. Today the same facts live in `.opal_quantities`, `.opal_selectivity_forms`, `.opal_form_parameters`, the adapter's form-to-code map and spec §5.12/§7.2. Refactor in #243 (setup reads the same list) or at the start of stage 1b.
* **Selectivity not limited to 6 parameters (user, 2026-12-14).** Forms such as cubic splines with any number of nodes (DESIGN §7 already names cubic-spline selectivity; IOTC yellowfin, blue shark; roadmap after April). The configuration tables already hold any number of `index` rows per version; the 6-slot limit is the 0.2.0 engine's `par_sel` (spec §5.12 says "engine slots 1-6 in stage 1a"). Decided (user, 2026-12-14): reserve the place for spline knots in stage 1a (spec text and representable rows in #243's spec work; setup rejects with a stage message). Proposals: (1) the number of parameters of a form comes from the form registry and may depend on form options (e.g. number of knots), never a fixed 6 in the spec or setup; (2) a place for form options that are not parameters (spline knot positions, spline type), e.g. rows keyed like parameters or a form-options table, reserved in 1a so stage 1b/5 adds no format change; (3) #243 checks slot counts against the registry and rejects forms the 0.2.0 engine cannot run with a stage message (spline: stage of the new engine); (4) the stage 1b engine takes per-version parameter vectors of varying length.

* **Engine readability as a central principle (user, 2026-12-17).** Principle 2 in DESIGN §2 ("Readability first, performance where it is measured") gains a tier. The population dynamics engine (`opal_model()` and the process functions it calls; stage 1b's event loop and operators) is held to the strictest standard; configuration, setup, I/O and fitting code are held to "clear and correct". Proposed text in §2, principle 2:
  * The engine reads like the model it implements: one function per process, names and symbols matching the documented equations (with a comment citing them), and no logic that is not the model (no validation, defaults, unit conversion or legacy handling; those belong in setup).
  * Engine changes are small and reviewable on their own. A change that makes engine code longer or harder to follow needs a reason in the PR text (a measured gain under the existing rule, or a modelling feature).
  * Configuration, setup, I/O and fitting code may be longer (validation, messages, conversions), but stays plain R, with one place per fact (the form registry, `.opal_option_codes`) rather than copies.
  * Review: every PR that touches engine files gets a readability check against these points, reported as a design question.
  Also add a line to §5.8 (code structure) pointing to it, and the review row in §1. Goes into the end-of-wave DESIGN PR; the pre-PR reviewer prompt applies it from now on.

* **Simulation and OSA for every model (user, 2026-12-18).** Every opal model can be simulated from and can give OSA residuals; no performance change (e.g. skipping zero-count composition cells) may narrow that. Builds for simulation or residuals use the full likelihood with every observation on the tape; estimation-only shortcuts are switched off there, with tests. Proposed for DESIGN §6 (invariants) in the end-of-wave DESIGN PR.
* **Diagnostics-forward presentation (user, 2026-12-18).** opal is a diagnostics-forward platform: its tools help analysts find and diagnose problems, with a statistically sound model as the goal. Proposed text for DESIGN §2 (a principle or a line under principle 1) and the article guidelines: in every article, vignette and report, data, fits and diagnostics come before stock status; management quantities (biomass, depletion, status against reference points) come after. Exception, stated in the article: bridging analyses and comparisons with legacy platforms show the management quantities alongside, because matching them is the point, but fits and diagnostics still lead. Reviewers check article section order against this. First case: `vignettes/io-yft-ss3-comparison.qmd` puts stock status before the fits and diagnostics (reorder; cleanup backlog).

* From the #248 usability review: the default selectivity priors (should well-informed slots get a weaker prior, or none?), the user origin of rows that verbs copy (the defaults message under-reports), and engine argument names in exported helpers (`get_bias_adj_vector()`).
* DESIGN §5.7 and App. A sdreport cost: the derived-uncertainty prototype on io-yft measured a fixed re-tape of 10-17 s plus about 2 ms per reported value, not 0.02-0.06 s per value. #303's text quotes 0.06 s.

## Notes from the user's development meeting (2026-12-14)
* Vignette (after the new interface, likely after the stage 6/10 engine work): annual dynamics (`dt = 1`) with monthly catch versus monthly dynamics (`dt = 1/12`) on the same data, showing what the within-step timing rules (one pulse at the catch-weighted month, monthly pulses, continuous F) change. Plan with the stage 6 or stage 10 work.
* Estimated F under MCMC with priors centred on a fixed-effect Baranov solution: recorded as a design question for the estimated-F model (DESIGN §5.6/§11; prototype 3 found a hierarchical F prior informs stock size). Answer given to the user: a data-derived F prior uses the catch twice and couples to the biomass scale; prefer hybrid Baranov under MCMC (prototype 3) or a hierarchical/random-walk F prior with a catch likelihood.

## Composition weighting (user, 2026-12-15)
* Dirichlet-multinomial (0.2.0's form, which is the SATURATING parameterisation: concentration theta x p, effective n = n(1+theta)/(n+theta), SS3 CompError 2; corrected 2026-12-17 after the PR 332 Gemini review, it was called "linear" here) is the default preset's composition likelihood; multinomial stays in the legacy preset. Evidence: `prs/246-data-driven-defaults/dm-experiment.md`.
* #248 vignette documents the choice: what DM does, effective n per fleet, the depletion shift against multinomial, how to switch with `weights()`.
* A post-fit diagnostic of data weights per component and fleet (`opal_data_weights(fit)`, #246 unless split out).
* Later: offer the LINEAR DM form (SS3 CompError 1, concentration n x theta x p) as a choice. The name reserved in #243, `"dirichlet_multinomial_saturating"`, names the form opal already runs: renamed to a linear-form name in the cleanup PR (user decision 2026-12-17).

## Review tiers (user decision, 2026-12-15)

* **Pre-PR and final reviews**: unchanged. A fresh Opus session covers all five areas (ORCHESTRATION.md reviewer prompt) and runs the full suite and R CMD check.
* **Fix checks** (after a review, Copilot or Gemini round):
  * Reuse the PR's last reviewer session (send_message), so there is no R reinstall or context reload. Keep reviewer sessions until their PR merges; archive them then.
  * The scope is the fix diff plus the callers it touches; a mutation check (revert each fix, its test fails); and the touched test files only.
  * The full suite and R CMD check are the worker's, then CI's on the PR.
  * If the reviewer session is gone, start a fresh Sonnet session with the same scope.
* **Doc-only or comment-only fix commits**: the orchestrator checks the diff itself; no reviewer.
* All push holds and conditions go in the first message to a worker, never in a follow-up.
* **Engine readability check (user, 2026-12-17):** a pre-PR review of a PR that touches engine files (`opal_model()` and the process functions it calls) checks it against the proposed engine-readability text in "End-of-wave 3 DESIGN.md proposals", as design questions.
* Record which reviewer (Claude, Copilot or Gemini) found each finding in STATUS, to judge later whether all three are needed.

## Devlog per merge (user decision, 2026-12-15)

* After every PR merge, the orchestrator pushes a NEW devlog entry `devlog/nico/YYYY-MM-DD-opal-pr-<n>-<slug>.md` to sandbox main (template in devlog/README.md, 15-40 lines). It covers what merged, the decisions taken and the lessons learned. The wave entry at the end of the wave stays, and links to these.
* The first catch-up entry covers PRs 282, 283, 286, 287 and 290 (`2026-12-15-opal-wave-3-merges-282-to-290.md`).
* Workflow and process decisions (review tiers, costs, tooling, GitHub settings) also get a devlog entry when made, not only at the end of the wave (user, 2026-12-15).

## PR tracking (user decision, 2026-12-15: option B)

opal's default branch stays `main`, and PRs target `dev`, so "Closes #N" neither links nor closes the issue. Every open-PR command therefore:
* passes `--milestone "<issue's milestone>"` to `gh pr create`;
* captures the PR URL and runs `gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "$url"`. This needs the `project` scope; if it is missing, run `gh auth refresh -s project` once.

The user closes the issue after the merge, if it is still open. No backfill of earlier PRs (user).

## Contract sweep and fuzz tests (user decision, 2026-12-15)

* **Pre-PR reviewer prompt addition (required, before any item-specific checks):** list every assumption the changed code's downstream consumers make (adapter, opal_obj(), data prep, verbs, print and summary readers): non-NA, positive, in range, exactly one row per key, string equality on result fields, and so on. Try an input that breaks each one. Report every case that does not end in a classed error or a correct result. The orchestrator's item-specific checks come after the sweep and never replace it.
* **Validation-heavy PRs** (setup, defaults, verbs): a deterministic fuzz test (single random edits to valid bundled configurations; property: classed error or finite objective). Write it with a cheap session (Sonnet) in parallel with the worker; failing cases go in a known-failure list until fixed.
* **Copilot:** one review per PR (premium requests count against the user's allowance); never re-request after fixes.
* **No `code-review` skill runs by workers** (cost).
* **Track findings by source** in STATUS (Claude pre-PR / fix check / fuzz / Copilot) to judge the effect.

## Fast R set-up (2026-12-16)

(Merged to main 2026-12-16, sandbox PR 35; since sandbox PR 36 (2026-12-17) the installer runs from a private copy, so briefs say just `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main.) Prebuilt `/opt/renv46` published as sandbox release `r-env-20261216-9f46c2a4` (768 MB zstd) by the `r-env-release` workflow (user-approved). `shared/setup/install-r-opal-fast.sh` downloads, verifies, checks and unpacks it in about 65 s, against about 39 min for the full build, and falls back to the full build on any failure. Until branch `claude/sandbox-prebuilt-r-env` merges to main, worker briefs say: `git fetch origin claude/sandbox-prebuilt-r-env && git checkout origin/claude/sandbox-prebuilt-r-env -- shared/setup && bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`.

## No Copilot until the quota resets (user decision, 2026-12-16)

Copilot's monthly allowance is used up. Until it resets:
* **Pre-PR reviewer prompt additions** (after the contract sweep). These are the classes Copilot kept finding and we missed:
  * Run every documented example, help example and spec snippet the PR adds or changes, as written.
  * Exercise each changed path:
    * with random effects (`random = "rdev_y"`);
    * after `opal_update()`;
    * with a user-supplied map, bounds and parameters;
    * on every bundled model.
  * Every exported entry point the PR touches raises the classed errors the PR or spec claims (try one invalid value per argument).
  * For every new validation rule: name a valid input it now rejects, and try it.
* **Fix checks** ask the same "which valid input does this fix now reject or break?" question and try the paths above that the fix touches. Two of Copilot's three catches on 2026-12-16 were regressions from our own fixes.
* **Gemini** takes Copilot's place, if the user still has it: the orchestrator writes `prs/<branch>/gemini-review-prompt.md` (template: `prs/242-legacy-preset/gemini-review-prompt.md`) once the PR is open. Findings are triaged like Copilot's, with replies drafted for the user.
* Release PR 326 merges on CI. Its contents each had a Copilot review, and the release had the full release review.

## Workflow refinements (user decision, 2026-12-17)

### Two-worker tests (pilot on the cleanup PR, then for code PRs with a spec)
1. **Worker:** writes code and its own tests as now, and sends the early design message: signatures, error classes, affected bundled models. The orchestrator accepts it.
2. **Spec test author (Sonnet, in parallel):** gets the issue, the spec sections and the accepted design message only, never the implementation. Writes tests on fork `tmp-<n>-spec-tests`:
   * documented examples, run as written;
   * each path with random effects, after `opal_update()`, and with supplied map, bounds and parameters;
   * every bundled model;
   * one invalid value per exported argument;
   * one valid input next to each new rule.
   Fast tests only, and no skips.
3. **Reconciliation, by the test author** when the worker reports ready. It runs its tests against the worker's branch and classifies every test of both sets in a table in `prs/<branch>/test-reconciliation.md`:
   * **duplicate:** keep the stronger one;
   * **spec test passes, new:** add it as a regression test;
   * **spec test fails:** a finding; the worker fixes the code, not the test;
   * **disagreement:** spec ambiguity; to the orchestrator, and to the user if it is a design call;
   * **worker test without a spec counterpart:** an implementation detail, or a spec gap noted for the spec.
4. **Merging:** the agreed spec tests go into the PR as their own commit. The worker may not change them without the orchestrator's approval.
5. **Pre-PR reviewer:** checks the reconciliation table. The contract sweep stays.
6. **Pilot measure:** spec tests that failed (bugs found before review) against those that found nothing new, recorded in STATUS by source.

### Refinements
1. **Sonnet by default for workers.** Opus for PRs with real design choices (e.g. stage 1b engine work), stated to the user when chosen. Pre-PR reviewers stay Opus.
2. **One worker per PR, archived at merge.** A follow-up gets a new worker: fast R set-up plus the brief. Reviewers are kept until their PR merges, for fix checks.
3. **Conflict check after every merge:** `git merge-tree --write-tree upstream/dev <branch>` for each open PR branch, and an immediate rebase on conflict. After a rebase, the orchestrator confirms the PR diff equals the reviewed one apart from the resolution, as for PR 324.
4. **Leaner orchestrator.**
   * Routine reading (CI states, review comments) goes to the Haiku monitor. It reads and quotes inline comments verbatim, and never makes triage calls.
   * A fresh orchestrator each wave, so STATUS, this README and the devlog must stay current.

### Wave clean-up deliverables (user, 2026-12-17)
At the end of each wave, besides the workflow re-evaluation, the devlog entry and the DESIGN.md proposals PR, give the user:
* new README text for the GitHub project "opal roadmap" (`gh project` 1, owner N-DucharmeBarth-NOAA). Start from the current README, which the user fetches with `gh project view 1 --owner N-DucharmeBarth-NOAA --format json --jq .readme`;
* markdown for a project status update: status (on track / at risk / off track), start and target dates, and what was done, what is next, risks and decisions needed.

### Wave clean-up: re-evaluate the workflow
At the clean-up of every wave, the orchestrator re-evaluates the workflow and proposes refinements to the user before the next wave starts. It uses:
* findings by source;
* the cost per session and role (`get_session` usage, through a subagent);
* rounds per PR;
* what each review found or missed.

It looks for three things: better development, harder testing and reviewing, and more efficient token use. Accepted changes go into the plan and a devlog entry.
