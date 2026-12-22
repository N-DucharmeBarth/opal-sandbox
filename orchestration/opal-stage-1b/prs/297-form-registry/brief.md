# Worker brief: #297, one form registry

Checkout `/home/user/opal-297`, branch `297-form-registry` from `upstream/dev` 3c0a5322 (#353, #354 and #355 are in). Only this worktree; `/home/user/opal` and `/home/user/opal-*` belong to others. Notes and drafts: this folder (`/home/user/s1b`, branch `claude/opal-stage-1b-orchestrator`; pathspec commits, `git pull --rebase --autostash` first).

R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8`, `Rscript --no-init-file`.

Read:

* `/home/user/opal-sandbox/CLAUDE.md`; the issue, `../../issue-draft-05-form-registry.md` (scope and acceptance).
* The user's wave 3 proposals, both dated 2026-12-14: "Form registry" and "Selectivity not limited to 6 parameters" (`git -C /home/user/s1b show origin/claude/opal-milestone-1-orchestrator:orchestration/opal-milestone-1/README.md`, lines 272-278).
* ENGINE-SPEC (`git show origin/296-engine-spec:dev/ENGINE-SPEC.md`): 3.3, R4, R15, R16, R51, section 12 (#297 row).
* DESIGN (`git show origin/design-wave-3:dev/DESIGN.md`): 5 (above all 5.8), 6, 7, and the #297 row of section 9.
* `dev/CONFIG-SPEC.md` 5.9, 5.12, 5.12a, 7.1, 7.2, 9.5; `.github/CONTRIBUTING.md`.
* Code: `R/opal-forms.R`, `R/opal-verbs-form.R`, `R/config-defaults.R`, `R/config-biology.R`, `R/config-parameters.R`, `R/opal-structure.R`, `R/opal-selectivity-units.R`, `R/opal-setup*.R`, `R/opal-legacy.R`; tests `test-opal-setup.R` (from line 550), `test-string-options.R`, `test-opal-structure.R`.

Binding points:

* One place per fact. Lists known to repeat the registry: `.opal_quantities`, `.opal_selectivity_forms`, `.opal_form_parameters`, `.opal_legacy_sel_forms` with `.opal_option_codes$sel_type_f`, `.opal_selectivity_slots`, `.opal_form_targets`, and the numbers 6 and `5:6` in the code. Find the rest.
* No behaviour change: tables, messages, engine inputs and objective are identical before and after on every bundled model and the test configurations. Show it with stored output from 3c0a5322, not by reasoning.
* The 0.2.0 engine keeps its integer codes and its six columns of `par_sel`; that limit belongs to the adapter, not to setup or the verbs.
* The engine function of a form is an entry of the registry, for #298 and #299 to use. Do not write new engine code. Nothing in the registry may need RTMB when it is read (invariant 3).
* A form registered by a test needs no other code change: a toy form with two slots, and one whose slot count is set by option rows. Say in the design how a test registers one and removes it. User-registered forms are later work (DESIGN 7): do not export an interface, and do not block one.
* Plain readable R. The change should remove more lines from `R/` than it adds, or the PR text says why not.
* Statistical correctness before speed (R55).
* **Credit for borrowed work** (user rule, 2026-12-22): code, equations and design ideas taken from another source are credited where they are used and in the PR text, with the original source as well as the place it was found (`git show origin/design-wave-3:.github/CONTRIBUTING.md`, "Credit for borrowed work"). If a registry entry carries a form's function or defaults taken from Stock Synthesis or a paper, keep or add the citation.
* Never write to upstream; push only this branch or `tmp-297-*`, to the fork. No NEWS edit (NEWS text goes in `pr-draft.md`).
* Open branches that touch nearby files: `359-bias-adjustment`, `357-raw-inputs-osa-include`, `356-recruitment-deviations`, `307-reference-harness`, `296-engine-spec`. `git merge-tree` clean against each where possible; report conflicts.

## Phase 1: design message only (now)

Write no package code yet; experiments in a temporary folder are fine. Write `design.md` here, at most two pages: the fields of an entry with types and an example of each kind of form; the internal accessor functions with exact signatures, return values and errors; every duplicate list and hard-coded count found (file:line) and what replaces it; which existing messages could change (default: none); how a test registers a toy form; how the documentation is tested against the registry; how the before-and-after comparison is made; the grep test for lists outside the registry and its allowed exceptions; conflicts with the open branches. State open questions with your default. Commit that file (pathspec), push, stop. Final reply 20 lines or fewer. You are resumed for phase 2 once the design is accepted. An independent author writes tests from the issue, ENGINE-SPEC and `design.md` only, so signatures and messages there must be exact.
