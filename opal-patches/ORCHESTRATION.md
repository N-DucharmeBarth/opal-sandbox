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

* opal's `README.md` is made from `README.Rmd`: edit the `.Rmd` and render it. The
  fork's `document.yaml` and `render-rmarkdown.yaml` push commits to PR branches,
  so read `git log upstream/dev..origin/<branch>` on the fork just before a PR is
  announced, not the worker's last report (2026-12-24: a rebuilt README dropped
  the credits of #396).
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
and review is checked against. Read it from opal's `dev`.

* **Planning**: the orchestrator checks each plan item against DESIGN.md §2
  (goals and design principles), §6 (invariants) and §7 (forward-compatibility
  checklist) and adds a one-line design note per item in the plan or
  `STATUS.md` ("fits", or the section it touches and how). A conflict goes to
  the user before a worker starts on that item.
* **Workers** read §5-7 and put any conflict in their early design-questions
  message, with the default they proceed with.
* **Reviewers** check a fifth area, forward compatibility and design
  principles (§2, 6, 7, 8), reported as design questions, never blocking.
* **Design decisions** go into DESIGN.md within the wave they are made in
  (see "Recording decisions"). The end of a wave is the check that none is
  left over, not the time to start.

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

## Recording decisions (user rule, 2026-12-22)

A decision the user makes is recorded where its readers look, not only in a
session's `STATUS.md`. Between 12 and 22 December design decisions piled up in
two separate lists while `dev/DESIGN.md` stood still, and three topics had no
devlog entry. These rules prevent a repeat.

| Kind of decision or lesson | Permanent home | When |
| --- | --- | --- |
| Architecture, principles, invariants, roadmap, open questions | opal `dev/DESIGN.md` | docs PR within a week, and before any specification that relies on it is reviewed |
| Configuration tables, verbs, messages, error classes | opal `dev/CONFIG-SPEC.md` | in the PR that implements it |
| Engine inputs, loop, likelihoods | opal `dev/ENGINE-SPEC.md` (#296) | in the PR that implements it |
| How to contribute to opal: tests, review, style, articles | opal `CONTRIBUTING.md` | with the DESIGN.md docs PR |
| User-visible behaviour | opal `NEWS.md` | in the PR |
| How our sessions work: roles, reviews, models, messages | this file | same day |
| Access, commands, set-up of the sandbox | `CLAUDE.md` | same day |
| What happened, why, and lessons | `devlog/` | same day for a decision; after every merge; at the end of a wave |
| Work still to do | an opal issue, or `OPEN-ITEMS.md` until it is posted | same day |

* The orchestrator logs a decision in `STATUS.md` when it is made, with the
  word `DECISION` and the home it goes to, and records it there the same day.
  If the home is an opal document, it adds a line to `OPEN-ITEMS.md` until the
  PR merges.
* `orchestration/<job>/OPEN-ITEMS.md` is one list across all streams, with an
  owner and a "done when" per line. There is one such file at a time, kept by
  the top-level orchestrator. Sub-orchestrators send it their items.
* At every merge the orchestrator goes through `OPEN-ITEMS.md` and pushes the
  devlog entry for that PR.
* Job records reach sandbox `main` by PR at the end of each wave. A new
  session reads `main`; a record on a branch is not found.
* **Test integrity comes before test speed** (user, 2026-12-23). A PR that speeds up
  tests keeps every expectation and tolerance, shows with deliberate breaks that
  the old and the new version both fail, and a separate reviewer repeats a sample.
* **Hand-worked tests stay.** When a separate author's tests are merged with the
  worker's, a test with answers worked out by hand is dropped only if another
  hand-worked test has the same answers; "covered by the worker's test" is not
  enough, since that test may share code with what it checks (Gemini on #298,
  2026-12-24). Every table and column a change makes gets one deliberate break
  that a hand-worked test must catch.
* **Check a numerical method at the edges of its range before recommending it**,
  against a known answer: for approximations over random effects, small and large
  observation error against the random effect; for counts, every value of a small
  case (2026-12-24, #393: a residual method that three checks called exact was
  wrong where the index error was small).
* A kickoff brief names the binding rules (this file, the job's README, both
  design documents and `OPEN-ITEMS.md`) instead of restating some of them.

## Current rules (user decisions, 15 to 22 December 2026)

These replace the older sections above where they differ.

* **Two-worker tests** on every code PR with a specification. A second worker
  writes tests from the issue, the specification and the accepted design
  message only, without seeing the implementation, then reconciles both sets
  in `prs/<branch>/test-reconciliation.md`. Full procedure:
  `orchestration/opal-milestone-1/README.md`, "Workflow refinements".
* **Models.** Workers and test authors run on Sonnet by default; Opus for PRs
  with real design choices, named to the user. Pre-PR reviewers are Opus. CI
  and comment reading is Haiku.
* **A fresh orchestrator once per wave**, and a fresh CI reader. The old one
  writes a handover (state, open items, how the user likes to work) and tests it
  by having the new session say what comes next from the files alone.
* **Sessions.** One worker per PR, archived at merge. The reviewer of the
  final head is kept until the PR merges, for fix checks.
* **Before any review** the worker runs the memory benchmark cases when the
  change affects building or fitting a model, and the extended tests for what
  it touches (`OPAL_EXTENDED_TESTS=true`), and puts the numbers in its notes.
* **Reviews before a PR opens**: one Claude review with the v2 prompt below,
  then Gemini. The same Claude reviewer checks the fixes to both. A second
  Claude review is the fallback when the user cannot run Gemini within a day or
  so. Fixes go to a `tmp-*` branch. The PR branch moves only after the fix check: by the same
  reviewer for code, by the orchestrator for text or tests only.
* **External reviews.** Gemini reviews code PRs. The user runs it by hand, up
  to three at a time, from `prs/<branch>/gemini-review-prompt.md`, which states
  R 4.6.2. Documentation-only and test-only PRs get one Opus review instead.
  Copilot reviews again from 1 January 2027.
* **Engine changes** get a readability check against the rule in DESIGN.md §2.
* **After every merge**: `git merge-tree --write-tree upstream/dev <branch>`
  for each open branch, and a rebase at once if it conflicts.
* **Project board.** "In progress" means that work on the issue has started: a
  worker is running, a PR is open, or a part is done and the rest waits (user,
  2026-12-23; before, only the first two). "Todo" is for work not started.
* **Messages to the user** hold only what needs an action, a decision or an
  input, with commands that run without editing. After a break: a short summary
  first, then the actions, then the decisions one at a time, in plain words.
* **Asking for a decision.** Say what each option changes for results, accuracy
  and speed before asking, not after. Check numbers that carry the choice.
* **A decision is recorded only when the user has made it.** Until then the text
  says it is open or *(proposed)*.
* **Statistical correctness comes before computational gains** unless the user
  explicitly overrules it (DESIGN.md section 2). Workers state the size of any
  approximation; reviewers look for bias, double counting and dependence on
  units or arbitrary constants.
* **Credit.** Code, equations and design ideas taken from a repository, a paper
  or another platform are credited where they are used and in the pull request
  (opal's CONTRIBUTING, "Credit for borrowed work").
* **A pull request is ready only when every check on its final head has been
  read to the end.** The orchestrator schedules the reading when it moves the
  branch; "still running" is not a result.
* **Commands for the user** run in Git Bash on Windows. `Rscript` is not on its
  PATH, so a script finds R 4.6.2 under `%LOCALAPPDATA%/Programs/R` first.
  Several commands go in one script in the sandbox that is safe to run twice.
  Name the `gh` login a script needs, and have it check.
* **Before a throwaway branch is deleted**, anything a later stage could reuse
  is archived in the sandbox first.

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
9. At the end of each wave: the wave's devlog entry; `OPEN-ITEMS.md` gone
   through line by line; a check that every `DECISION` in `STATUS.md` has
   reached its home; **side lists emptied** (user decision, 2026-12-23): every
   item of a gap list, backlog, review question put off or "for later issues"
   paragraph of a PR text is in an issue, a design document or `OPEN-ITEMS.md`,
   or is dropped with a reason. "Routed to stage 1b" is not a home; the issue
   or section that names it is. The job's records merged to `main` by PR; and
   the workflow re-evaluation below.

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
> in `pr-draft.md`. Credit borrowed code, equations and ideas where you use
> them. State the size of any statistical approximation. Verify once (tests,
> `R CMD check`, render what you touch), and run the memory cases and extended
> tests that your change can affect before you report it ready.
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

### Reviewer prompt (v2, pilot from #342; user decision 2026-12-18)

Why v2. Across wave 3 (#321, #322, #328, #329, #336) the user-run Gemini
reviews kept finding what the Claude pre-PR reviews missed: other ways objects
reach the changed code (legacy import, stored objects), shape and size edge
cases, other readers of a changed flag, file-format mismatches, tests that skip
in a plain local run, quoting and paths on another OS. The likely causes:
* v1 reviewers were anchored by the worker's notes and the orchestrator's
  focus list;
* v1 asked them to confirm the worker's tests (mutation checks) rather than
  build new failing inputs;
* they ran only in CI-like Linux set-ups;
* they share the author's model priors.
v2 changes the prompt to address the first three. For large PRs, also use
reviewer diversity: a Fable reviewer, or two narrower sessions. Compare each
pilot review with the later Gemini review at the wave clean-up.

> You are the pre-PR reviewer for opal branch `<branch>` (fork
> N-DucharmeBarth/opal) at head `<sha>`, base `upstream/dev` `<sha>`; issue
> #<n>. You did not write this code. Your job is to find what is wrong with
> it, not to confirm what is right. Report only: never push to the fork.
>
> **Read only these at the start:** CLAUDE.md; the issue text
> (`<issue draft path>`); the diff (`git diff upstream/dev...<sha>`) and the
> code around it; opal's `dev/DESIGN.md` §2, 5-7 and `dev/CONFIG-SPEC.md`; and
> the project lead's decisions, listed here: <decisions>. Do NOT read the
> worker's notes, pr-draft or test counts, or earlier review files, until your
> findings are written. Setup: attach the fork read-only (add_repo), clone it
> to /home/user/opal and add upstream. R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`,
> then CLAUDE.md's exports, and run R with `--no-init-file`.
>
> **Pass 1: discovery. Do not read the PR's tests yet.**
> 1. **Counterexamples first.** Spend most of your effort building inputs that
>    break the change. Every finding needs a minimal R snippet you ran, with
>    its actual output. Standing input list (examples, not a checklist):
>    * sizes 0, 1 and n+1;
>    * wrong shapes, transposed matrices, extra dimensions;
>    * NA, NaN, Inf, negative values;
>    * duplicate, empty or unknown names;
>    * one fleet, season or index against several;
>    * sub-annual `dt`;
>    * partitions and groups;
>    * mapped-off, fixed and shared parameters;
>    * phases;
>    * random effects.
> 2. **Entry-path table (required).** For each behaviour change, list every
>    way an object reaches it, and test the plausible ones:
>    * a new configuration (`opal_config()` plus verbs);
>    * `opal_from_legacy()` / the legacy preset;
>    * `init_from()`;
>    * `opal_read()` of a stored object;
>    * `opal_from_fit()`;
>    * the bundled models (opakapaka, io_yft, wcpo_bet, opal_baseline);
>    * the sandbox case-study converters.
> 3. **Caller sweep (required table).** For every changed function, field,
>    flag or message, grep all readers and writers (`R/`, `tests/`,
>    `vignettes/`, `dev/`, `data-raw/`). List each with a verdict (affected or
>    not, and why), and test the risky ones. A fix applied in one place but
>    not its siblings is a finding.
> 4. **Run like a contributor.** As well as CI's way, run the touched tests
>    from a fresh checkout with plain `devtools::test()` and no environment
>    variables. Note anything that silently skips. Also check paths, encodings
>    and quoting that would differ on Windows or macOS.
> 5. **Outputs and figures (plot, report or article PRs).** Render the
>    affected article or figures and look at them. Check axis values, units
>    and labels against the numbers they come from (e.g. R0 in the stated
>    count unit). For several models or objects, check they are aligned on
>    calendar time and named series, not on internal step or row numbers.
> 6. **Docs against code.** Articles and reports put data, fits and diagnostics before stock status (diagnostics-forward; legacy comparisons may show management quantities alongside, but fits still lead).
>    **Also:** Roxygen, NEWS text (in pr-draft, read in pass 2),
>    CONFIG-SPEC rows and messages: each must say what the code does.
>
> 7. **Statistics.** Does the change bias an estimate, count data, a prior or
>    a penalty twice, or make a result depend on a unit or an arbitrary
>    constant? Is every approximation stated with its size? Correctness comes
>    before speed.
> 8. **Credit.** Code, equations and design ideas from elsewhere are credited
>    where they are used and in the pull request.
>
> **Pass 2: the tests and the worker's claims.** Now read the PR's tests,
> notes and pr-draft.
> * For each pass-1 finding, say whether an existing test would have caught it.
> * Mutation-check the main fixes: revert each and run its tests.
> * Check for test leaks and weakened assertions.
> * Check each claim in the notes and pr-draft (numbers, timings, "verified").
>
> **Design questions** (DESIGN §2, 6, 7, 8), never blocking:
> * hard-coded single sex, area, season or time step;
> * layouts a partition would break;
> * options without a default, fishery-term name, message or example;
> * wrappers that do more than write tables;
> * readability costs without a benchmark.
>
> **Output:** `orchestration/<job>/prs/<branch>/review.md` on sandbox branch
> `<review branch>`, containing:
> * findings ranked blocking / should-fix / nit, then design questions;
> * for each finding: file:line, the snippet and its output, **verified** or
>   **plausible**, and a suggested fix;
> * the entry-path table and the caller sweep table;
> * what you checked and found clean.
> After writing, read any earlier review files of this PR and mark each
> finding new or repeat. Send the orchestrator (<id>) one message: counts per
> severity, one line per blocking and should-fix finding, and the file path.
> Never quote external text. Then stay idle: you'll do the fix check later.
>
> For docs-only PRs, replace pass 1 with: every function, argument,
> behaviour, link and version claim against the code at the head; evaluated
> examples run; links from `.github/*.md` to files outside the pkgdown site are
> absolute URLs.

v1, the previous template, is kept in git history (before this commit). Fix
checks keep their scoped form: each finding fixed, a mutation check per fix,
and the touched tests plus anything the fix could affect.

## Wave clean-up: workflow re-evaluation (user decision, 2026-12-17)

At the clean-up of every wave, the orchestrator re-evaluates this workflow and proposes refinements to the user before the next wave starts. It looks for better development, harder testing and reviewing, and more efficient token use, and draws on:
* findings by source;
* the cost per session and role;
* rounds per PR;
* what reviews found or missed.

The accepted refinements are in "Current rules" above.

---
_Written by Claude Code from the fit roadmap's records, 2026-12-07._
