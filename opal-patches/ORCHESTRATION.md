# Token-efficient orchestration of multi-PR work

How to run a batch of opal issues across Claude Code sessions with far less
token use than the fit roadmap (#181-#195, 2026-12-04 to 12-07). Read
`CLAUDE.md` first (R set-up, the fork workflow, GitHub access); this page is
about how sessions are organised and how they talk.

## What the fit roadmap cost, and why

| Session | Cost (USD) | Context at the end |
| --- | --- | --- |
| Orchestrator | ~99 | 765k tokens |
| CI reader | ~35 | 369k |
| Track A (3 PRs) | ~35 | 462k |
| Track P (4 PRs + #213) | 40+ | 510k+ |
| Track Y (2 PRs) | 25+ | 360k |
| Track D (4 PRs) | ~20 | 337k |
| #199 worker (1 PR, Sonnet, one report) | ~1.15 | 133k |

The #199 worker, run the way this page describes, cost about 1/20 of a long-lived track per PR.

Almost all of it was **cache reads**: every turn re-reads the session's whole
context, so cost per turn grows with the session's age. The drivers were:

1. **Long-lived sessions.** One session per track (3-4 PRs) and one
   orchestrator for the whole batch, so late turns re-read hundreds of
   thousands of tokens.
2. **Many small turns.** Every status relay ("CI running", "rebased",
   "still waiting") woke the orchestrator, often a track too, and produced a
   user-facing message. Roughly half the orchestrator's turns changed nothing.
3. **NEWS.md rebase churn.** Every PR added to the top of `NEWS.md`, so each
   merge put the other open PRs in conflict: about half of all rebases were
   NEWS-only, each costing a track turn, a push, a CI run and relays.
4. **Late reviews.** Copilot reviews requested after CI was green meant a
   second round (fix, push, CI, relay) per PR.
5. **A relay-only CI reader** on the largest model, holding a growing context
   to pass on `gh api` output.

## The workflow

### 1. Sessions are short-lived: one per PR

* **One worker session per PR**, created when the PR's dependencies have
  merged (not one per track). It starts cold from the repository's files, so
  everything it needs must be written down (step 4). It is archived when its
  PR merges.
* **The orchestrator is short-lived too.** Its memory is the status file, not
  its context: start a fresh orchestrator per wave (or per day), seeded with
  "read `CLAUDE.md`, the plan and `STATUS.md`, then continue". Archive the old
  one. Use `/compact` if a session must continue past ~200k tokens.
* **Archive finished sessions immediately.** An idle session costs nothing,
  but a finished one that is still messaged does.

* **Session titles follow one convention** (user rule, 2026-12-09), set with
  `create_session`'s `title` (or `set_session_title`):
  * `Orchestrator: <job name>`, e.g. `Orchestrator: opal #228 README & vignettes`;
  * `Worker: <job name>; <task>` for every session an orchestrator starts,
    including reviewers, fixers and readers, e.g.
    `Worker: opal #228; implement`, `Worker: opal #228; pre-PR review`,
    `Worker: opal #228; review fixes`, `Worker: opal #228; read issue`.
  The job name is the same across the orchestrator and all its workers, so
  one job's sessions sort and search together.

* **Layout (user rule, 2026-12-09).** Each job keeps its files in
  `orchestration/<job>/`, where `<job>` is the session titles' job name in
  kebab case (e.g. `orchestration/opal-228-readme-vignettes/`): `README.md`
  (plan), `STATUS.md` (memory), `issue-draft-*.md`, and per PR
  `prs/<branch>/{notes,pr-draft,review}.md`. These paths are whitelisted
  once in `.gitignore`; add no per-job rules. `opal-patches/` is only for
  `git am` patch series and opal snapshots (and this file). Earlier jobs'
  folders under `opal-patches/` (fit-roadmap, release-0.2.0,
  228-readme-vignettes, design-doc) stay where they are, because devlog
  entries link to them.

### 2. Messages are few and final

* Workers report to the orchestrator **once**, when the PR branch is ready to
  open (branch, head, base, verification, open questions), or when blocked or
  a decision belongs to the user. No progress reports, no "pushed, CI
  running".
* Decisions are batched: a worker collects its design questions in one early
  message with its proposed defaults and carries on with the defaults.
* The orchestrator writes to the user only when the user has something to do
  (open, merge, decide, post) or asked a question. Routine events go into
  `STATUS.md` silently; the user reads it when they want detail.

### 3. CI is read on demand, not relayed

* The session that owns the fork cannot attach upstream (both repositories
  are named `opal`), so upstream API reads need a second session. Keep it, but:
  * start it with upstream as its source (`create_session` `source_url`
    https://github.com/N-DucharmeBarth-NOAA/opal): that gives `gh api` read.
    Attaching upstream with `add_repo` read to a session started elsewhere
    gives anonymous git only, and every `gh api` call is refused (403);
  * run it on a smaller model (`model: "sonnet"` or `"haiku"` in
    `create_session`; it only runs `gh api` GET and summarises);
  * give it a fixed reply format and ask for **one message per PR when CI has
    finished** (or at once on a failure or a review);
  * ask it for reviews only when the user has requested one.
* Alternatively the user pastes `gh pr checks <n> --repo ...` output when they
  open or merge a PR, and no CI session is needed.

### 4. Everything a cold session needs is in files

* The plan (`orchestration/<job>/README.md`): issues, dependencies, merge order, branch
  names, the worker prompt.
* `STATUS.md`: one row per issue; the log at the bottom; updated with one
  commit per event (not several).
* Per PR: `prs/<branch>/notes.md` (base, head, verification, decisions) and
  `pr-draft.md`. A worker's first act is to read these; a resumed orchestrator
  needs nothing else.
* Issue drafts in the sandbox (`orchestration/<job>/issue-draft-*.md`) so
  workers never depend on reading upstream issues.

### 3a. Worker messages and approvals (lessons, 2026-12-10)

* A cross-session message that quotes external text (an issue or PR body,
  comments, CI logs) is held by the session service for the account
  owner's approval; `extra_allowed_tools` cannot pre-approve it and the
  orchestrator cannot answer it. Workers never quote external text in a
  message: they put it in their final reply or a file and send a short
  pointer; the orchestrator reads it with `list_events` or from the branch.
* A container restart (`worker_epoch` in `get_session` goes up) kills the
  worker's background jobs and can drop a message sent at the same moment.
  After sending an addition to a running worker, check the epoch; re-send
  if it changed.
* Prototype before deciding: small sandbox prototypes (one worker each)
  settled design decisions cheaply and changed two defaults
  (`orchestration/opal-milestone-1/prototypes/`).

### 4a. The design document

opal's `dev/DESIGN.md` (goals, target architecture, invariants,
forward-compatibility checklist, roadmap) is the reference every plan, worker
and review is checked against. Until it is merged into opal's `dev`, use
`opal-patches/design-doc/DESIGN.md` in this repository.

* **Planning**: the orchestrator checks each plan item against DESIGN.md §2
  (goals and design principles), §6 (invariants) and §7 (forward-compatibility
  checklist) and adds a one-line design note per item in the plan or
  `STATUS.md` ("fits", or the section it touches and how). A conflict goes to
  the user before a worker starts on that item.
* **Workers** read §5-7 and put any conflict in their early design-questions
  message, with the default they proceed with.
* **Reviewers** check a fifth area, forward compatibility and design
  principles (§2, 6, 7, 8), reported as design questions, never blocking.
* **End of wave**: the orchestrator proposes DESIGN.md updates to the user
  (new decisions for §9, roadmap progress in §8, answered or new open
  questions in §11) in its one end-of-wave message; the user decides, and an
  accepted update goes in as a docs PR into `dev`.

### 5. Avoid conflicts that exist only to be rebased

* **NEWS: no edits in feature PRs.** Each PR puts its NEWS entry in its
  `pr-draft.md` (and in `notes.md`); one release-prep PR at the end of the
  batch writes them all into `NEWS.md`. If opal later adopts NEWS fragments
  (`news/<issue>.md`, combined at release), use those instead.
* Merge order is planned so PRs touching the same function land in sequence
  (#195's refactor first worked well); unrelated PRs can be open together.
* A PR that is out of date with `dev` but has no conflict does not need a
  rebase: GitHub merges it with a merge commit. Its CI tested the merge with
  `dev` as it was when CI ran, so re-run CI (or rebase) only when the newly
  merged work touches the same code.

### 6. Reviews and verification once, early

* **Pre-PR review worker (every PR; user decision 2026-12-09).** When a
  worker reports its branch ready, the orchestrator starts a fresh reviewer
  session (never the author) before the user opens the PR: Opus for code
  PRs, Sonnet for docs or mechanical PRs. It backstops the Copilot review,
  which is not always available. The reviewer is **report only**: it never
  pushes to the PR branch; it writes `prs/<branch>/review.md` to its own
  sandbox branch and sends one message. The orchestrator checks each claim,
  sends blocking and should-fix findings to a fixer (the original worker if
  alive, else a short new session), turns out-of-scope ones into issue
  drafts, and asks the user only about decisions. The open-PR command goes
  to the user once the reviewed (and fixed) head is final. Prompt below.
* The user requests the Copilot review **when opening the PR**; the worker
  handles review and any CI failure in one round.
* Full local verification (all tests, `R CMD check`, render) once before the
  first push; after a NEWS-only or text-only change, rely on CI.

### 7. Model and effort per role

| Role | Model | Why |
| --- | --- | --- |
| Orchestrator | large, medium effort | judgement across PRs, short-lived |
| Worker, design or debugging PR | large | numerical and design work |
| Worker, mechanical PR (rebase, docs, data regeneration) | smaller | follows instructions |
| Reviewer, code PR | large | bugs, consistency, downstream, tests |
| Reviewer, docs or mechanical PR | smaller | claims against the code |
| CI reader | smallest | `gh api` GET and summaries |

### 8. Parallelism matched to review capacity

The user reviews and merges every PR, so more than two active workers mostly
wait. Two workers, with the next PRs queued in `STATUS.md`, kept the same
pace in this batch at much lower cost.

## Checklist for the next batch

1. Write the plan and issue drafts in the sandbox; the user posts the issues.
   Check each item against DESIGN.md §2, 6, 7 and add a design note per item;
   conflicts go to the user before any worker starts (§4a).
2. Start a fresh orchestrator with the kickoff prompt (below).
3. The orchestrator starts at most two workers, one per ready PR, with the
   worker prompt; the CI reader (small model) only if the user wants CI read
   for them.
4. Worker: read, implement, verify once, push, write notes and draft (NEWS
   entry in the draft), **one** report.
4a. Orchestrator: start the reviewer on the reported head; on its report,
   verify the findings, have them fixed (fixer session) and, after a fix,
   check the new head. Report only; the reviewer never pushes the PR branch.
5. Orchestrator: check the branch (`merge-base --is-ancestor`, head matches),
   one `STATUS.md` commit, one message to the user with the open-PR command
   (with `--no-maintainer-edit`) and "request a Copilot review now".
6. User: opens, reviews, merges; tells the orchestrator in one message
   (batched: "merged #x, #y; opened #z").
7. Orchestrator: sync the fork's `dev`, give the close commands, archive the
   finished worker, start the next.
8. End of batch: release-prep PR (NEWS, version), then the `dev` → `main`
   decision (`fit-roadmap/after-roadmap-main-release.md` is the template).
9. At the end of each wave, the orchestrator writes a devlog entry
   (`devlog/README.md`) and pushes it to `main` as it describes, and proposes
   any DESIGN.md updates (decisions, roadmap) to the user (§4a).

### Kickoff prompt (orchestrator)

> Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` and
> `orchestration/<job>/README.md`, then act as the orchestrator. Keep
> `orchestration/<job>/STATUS.md` as your memory and write to me only when I
> have something to do. Start at most two workers, one per ready PR, on the
> large model; start the CI reader on the smallest model only if I ask.

### Worker prompt

> You are the worker for opal issue #<n> (branch `<n>-<topic>`). Read
> `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, the plan and
> `orchestration/<job>/issue-draft-<...>.md`, and sections 5-7 of opal's
> `dev/DESIGN.md` (architecture, invariants, forward-compatibility checklist).
> Install R in the background first. Work from `upstream/dev`; push only `<n>-<topic>` to the fork and
> notes/draft to `<sandbox branch>`. Do not edit `NEWS.md`: put the NEWS entry
> in `pr-draft.md`. Verify once (tests, `R CMD check`, render what you touch).
> Send the orchestrator (<id>) exactly one message when the branch is ready or
> you are blocked, plus at most one early message with design questions
> (including any conflict with DESIGN.md) and the defaults you are proceeding
> with. Then stop.
> Work autonomously; anything that needs approval goes through the
> orchestrator (one message: what, why, exact command), never a prompt left
> waiting in your own session.

Create workers (and readers) with `extra_allowed_tools` covering what they
need (`mcp__claude-code-remote__send_message`, `add_repo`,
`register_repo_root`, Bash and the file tools): a reader's `send_message` sat
on a permission prompt nobody watched. The orchestrator relays every approval
to the user (user rule, 2026-12-09).

### Reviewer prompt

> You are the pre-PR reviewer for opal branch `<branch>` (fork
> N-DucharmeBarth/opal) at head `<sha>`, base `upstream/dev` `<sha>`; issue
> #<n>. Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, the plan, the issue
> draft and the worker's `prs/<branch>/notes.md` and `pr-draft.md`. You did not
> write this code: review it. Report only: never push to the fork. Attach the
> fork (`add_repo` N-DucharmeBarth/opal, read), clone it, add upstream, and
> diff `upstream/dev...<sha>`. For code PRs install R in the background first
> (read the diff meanwhile); you may start with the `code-review` skill on the
> diff, then check by hand. The five areas are required; the items under
> each are examples from past opal bugs, not a checklist to stop at: follow
> whatever the diff touches.
> 1. **Bugs**: edge cases (zero-length parameter blocks, one season/fleet,
>    mapped-off parameters, NA data, R >= 4.6 vs older saved objects).
> 2. **Consistency**: argument names, defaults, validation and error style,
>    return shapes and print/summary methods versus sibling functions; a fix
>    applied to one function but not its siblings.
> 3. **Downstream**: callers of every changed function (grep the package,
>    vignettes, `dev/`, `data-raw/`, the sandbox case studies); saved-fit
>    contract and checksums; `opal_globals()` for MCMC workers; pkgdown
>    reference index; the `timing-ab` harness against an older BASE.
> 4. **Test integrity**: each new test fails with the code change reverted
>    (run it); no leaks (`options()`, env vars, global RNG state, files in the
>    package tree, unremoved temp files, `setwd()`); no weakened assertions
>    (looser tolerances, removed expectations, new `skip_*()`); snapshot or
>    golden changes match the stated numerical impact.
> 5. **Forward compatibility and design principles** (opal's `dev/DESIGN.md`
>    §2, 6, 7, 8): hard-coded single sex, area, season or time step; return
>    shapes or table layouts a planned partition would break; options without
>    a default, fishery-term name, setup message or example; wrappers that do
>    more than write configuration tables; optimisations that cost
>    readability without a benchmark. Report these as **design questions**,
>    never blocking.
> For docs PRs (examples again, not a limit): every function, argument, behaviour, link and version claim
> against the code at the head; examples run if they are evaluated; links
> from `.github/*.md` to files outside the pkgdown site are absolute URLs
> (pkgdown renders those files; `dev/check-site-links.py` fails otherwise).
> Write `orchestration/<job>/prs/<branch>/review.md` (findings ranked:
> blocking / should-fix / nit, then design questions; file:line; concrete failure scenario;
> **verified** (reproduced) or **plausible**; suggested fix; plus what you
> checked and found clean) and push it to sandbox branch `<review branch>`.
> Send the orchestrator (<id>) one message: counts per severity, the blocking
> and should-fix findings in one line each, the review file path. Work
> autonomously; any approval goes through the orchestrator. Then stop.


## Wave clean-up: workflow re-evaluation (user decision, 2026-12-17)

At the clean-up of every wave, the orchestrator re-evaluates this workflow and proposes refinements to the user before the next wave starts. It looks for better development, harder testing and reviewing, and more efficient token use, and draws on:
* findings by source;
* the cost per session and role;
* rounds per PR;
* what reviews found or missed.

The current refinements (two-worker tests, Sonnet workers by default, one worker per PR, conflict checks after merges, a lean orchestrator) are in `orchestration/opal-milestone-1/README.md`, "Workflow refinements".

---
_Written by Claude Code from the fit roadmap's records, 2026-12-07._
