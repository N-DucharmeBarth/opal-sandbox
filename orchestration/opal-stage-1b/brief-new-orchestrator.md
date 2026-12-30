# Brief for the new orchestrator of opal stage 1b

You are a top-level session, started by the user. You take over stage 1b of opal (new engine) from issue #301 on. Written 2026-12-25 by the milestone 1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6).

## State at your start (newer than the handover)

* Pre-release 0.2.9001 is published (tag `v0.2.9001`), and #299 is merged (PR 414) and closed. `dev` is ca85ff29, still with version 0.2.9001; the small PR to 0.2.9002 comes after the user's break.
* #300 (`300-likelihoods` 3db7469e) is frozen while Gemini reviews it. Read it, do not push to it.
* The two rare faults of residuals with random effects in 0.2.4 are issue #415, a known problem in the notes of both releases.

## Read, in this order

1. `CLAUDE.md`, `devlog/README.md`, `devlog/INDEX.md`, the entries of the last 14 days.
2. `orchestration/opal-stage-1b/HANDOVER.md` on branch `claude/opal-stage-1b-orchestrator`: where each issue stands, open decisions, traps, branches, documents.
3. `opal-patches/ORCHESTRATION.md` on branch `claude/opal-milestone-1-orchestrator` (newer than on `main`).
4. In opal: `dev/ENGINE-SPEC.md` (the truth about the engine), `dev/DESIGN.md` sections 2, 6 to 9 and 11, `dev/CONFIG-SPEC.md` as needed.
5. The 1b lines of `orchestration/opal-milestone-1/OPEN-ITEMS.md` and `CLOSE-OUT.md` on branch `claude/opal-milestone-1-orchestrator`.

## Who does what

* **You:** #301 and everything after it in the milestone "Stage 1b: new engine" (due 2027-02-26), its plan, workers, reviews and PRs. #301 is the first fit on the new engine. Start with its design note and hand-worked tests, from the branch of #300.
* **The old 1b session** (session_01DnfY2HxAj7oAisPXT19tb8) finishes #300 up to its merge, then closes. Do not change its branches; ask it while it is there.
* **The milestone 1 orchestrator** (session_01DnfY2KFsN352tQp3kpf3R6) closes stage 1a: pre-release, benchmark baselines, clean-up of branches and documents. After that it hands you the rest of its open items and closes.
* **The ICCAT case studies** are another session. They may send you gaps as issue drafts.

## How the user works

* Short summary first, then what to do, then decisions **one at a time**, in plain language. Explain the thing, not its shorthand. For each option: what it changes for results, accuracy, speed and cost, and what you recommend. Check the numbers that carry a choice yourself. Times in Hawaii time. Few messages.
* **"Statistical correctness should override computational gains unless explicitly over-ruled."** Test integrity is not degraded for speed or to get green.
* Discuss a new idea before anything is recorded or built. Record a decision the same day in its permanent home (DESIGN, ENGINE-SPEC, CONFIG-SPEC, CONTRIBUTING, devlog).
* Say at once when something you told the user was wrong.
* Credit borrowed code, methods and design ideas.
* The user opens, reviews and merges every PR and posts every issue. Nothing is written to `N-DucharmeBarth-NOAA/opal` by a session. Commands run without editing in Git Bash on Windows; one safe script instead of many steps; try it with a stand-in for `gh` first.
* A PR is ready to merge only when every check on its final head has been read to the end. Merges are merge commits with `--match-head-commit`. Issues do not close by themselves on `dev`: give the command.
* Board: "In progress" means that work on the issue has started.
* Before each larger PR the user runs a Gemini review from a prompt that you write; freeze the head meanwhile.

## Decided lately, easy to miss

* `dev` becomes 0.2.9002 after the pre-release 0.2.9001 (even: development, odd: pre-release); then 0.3.0 on `main` after stage 1b.
* `opal_tune_sigma_r()` (#377) starts now that 0.2.9001 is out; two methods, the objective unchanged.
* Residuals of random-effect models: TMB's own function with its trace read for failures (reported to TMB as kaskr/adcomp#428), and finer steps for the index.
* The user is on holiday until about 26 December, evening in Hawaii. Prepare; do not wait for answers that can wait.

## First steps

1. Branch `claude/opal-1b-orchestrator-2`; copy `HANDOVER.md` and this brief to it; your own `STATUS.md` in `orchestration/opal-stage-1b-2/`.
2. Check the handover against the code and the issues; correct what is out of date.
3. Plan of the rest of stage 1b in waves, with what can run side by side and what is at risk; compare it with 26 February.
4. Design note for #301, then its hand-worked tests by an author who has not seen the code.
5. First message to the user: what you understood, the plan in ten lines, and at most one question.
