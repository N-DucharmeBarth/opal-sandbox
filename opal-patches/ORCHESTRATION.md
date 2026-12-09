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

* The plan (`<topic>/README.md`): issues, dependencies, merge order, branch
  names, the worker prompt.
* `STATUS.md`: one row per issue; the log at the bottom; updated with one
  commit per event (not several).
* Per PR: `prs/<branch>/notes.md` (base, head, verification, decisions) and
  `pr-draft.md`. A worker's first act is to read these; a resumed orchestrator
  needs nothing else.
* Issue drafts in the sandbox (`opal-patches/<topic>/issue-draft-*.md`) so
  workers never depend on reading upstream issues.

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
| CI reader | smallest | `gh api` GET and summaries |

### 8. Parallelism matched to review capacity

The user reviews and merges every PR, so more than two active workers mostly
wait. Two workers, with the next PRs queued in `STATUS.md`, kept the same
pace in this batch at much lower cost.

## Checklist for the next batch

1. Write the plan and issue drafts in the sandbox; the user posts the issues.
2. Start a fresh orchestrator with the kickoff prompt (below).
3. The orchestrator starts at most two workers, one per ready PR, with the
   worker prompt; the CI reader (small model) only if the user wants CI read
   for them.
4. Worker: read, implement, verify once, push, write notes and draft (NEWS
   entry in the draft), **one** report.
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
   (`devlog/README.md`) and pushes it to `main` as it describes.

### Kickoff prompt (orchestrator)

> Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` and
> `opal-patches/<topic>/README.md`, then act as the orchestrator. Keep
> `opal-patches/<topic>/STATUS.md` as your memory and write to me only when I
> have something to do. Start at most two workers, one per ready PR, on the
> large model; start the CI reader on the smallest model only if I ask.

### Worker prompt

> You are the worker for opal issue #<n> (branch `<n>-<topic>`). Read
> `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, the plan and
> `opal-patches/<topic>/issue-draft-<...>.md`. Install R in the background
> first. Work from `upstream/dev`; push only `<n>-<topic>` to the fork and
> notes/draft to `<sandbox branch>`. Do not edit `NEWS.md`: put the NEWS entry
> in `pr-draft.md`. Verify once (tests, `R CMD check`, render what you touch).
> Send the orchestrator (<id>) exactly one message when the branch is ready or
> you are blocked, plus at most one early message with design questions and
> the defaults you are proceeding with. Then stop.
> Work autonomously; anything that needs approval goes through the
> orchestrator (one message: what, why, exact command), never a prompt left
> waiting in your own session.

Create workers (and readers) with `extra_allowed_tools` covering what they
need (`mcp__claude-code-remote__send_message`, `add_repo`,
`register_repo_root`, Bash and the file tools): a reader's `send_message` sat
on a permission prompt nobody watched. The orchestrator relays every approval
to the user (user rule, 2026-12-09).

---
_Written by Claude Code from the fit roadmap's records, 2026-12-07._
