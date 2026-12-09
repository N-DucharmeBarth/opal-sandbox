# opal design document: brief (from the #228 orchestrator)

Supplied by the user on 2026-12-09:

* `DESIGN.md`: the living design document (goals, architecture, invariants,
  forward-compatibility checklist, roadmap) for opal's `dev/DESIGN.md`.
* `opal-design-doc.patch`: the opal-side change, written by the user. It adds
  `dev/DESIGN.md` (identical to `DESIGN.md` here), links it from
  `.github/CONTRIBUTING.md` and `.github/copilot-instructions.md` (including
  forward-compatibility and usability guidance for review), and adds it to
  `.Rbuildignore`. Checked: `git apply --check` succeeds on upstream `dev`
  `02a0ad2`.

Known issue: `DESIGN.md` line 547 joins two bullets ("observation time.- Return
shapes"); split them.

## Task (orchestrator)

1. Get the patch into opal through the fork workflow (`CLAUDE.md`), with a
   pre-PR review (`ORCHESTRATION.md` §6) and the usual paste-ready commands
   for the user. Target: the user asked for `DESIGN.md` "on `main`". PRs go
   into `dev` and reach `main` by a `dev` -> `main` merge; the #228 docs PR is
   also waiting for a docs-only `dev` -> `main`. Propose to the user: PR into
   `dev`, then one docs-only `dev` -> `main` carrying both (or ask if they want
   it directly into `main`).
2. Update the sandbox workflow to use the design document, as discussed with
   the user (#228 orchestrator, 2026-12-09):
   * planning: the orchestrator checks each plan item against DESIGN.md §2, 6,
     7 and adds a design note per item; conflicts go to the user before a
     worker starts;
   * worker prompt: read DESIGN.md §5-7; conflicts in the early
     design-questions message;
   * reviewer prompt: a fifth area, forward compatibility and design
     principles (§2, 6, 7, 8), reported as design questions, never blocking;
   * end of wave: propose DESIGN.md updates (decisions, roadmap) to the user;
   * `CLAUDE.md` pointer to `dev/DESIGN.md` in opal.
   Edit `opal-patches/ORCHESTRATION.md` (this branch carries the #228
   orchestrator's reviewer-step version) and `CLAUDE.md`.
3. Keep `STATUS.md` here, write one devlog entry at the end (`devlog/nico/`).

This branch was cut from `claude/opal-228-orchestrator` so it has the
reviewer step in ORCHESTRATION.md; both branches go to sandbox `main` later.
