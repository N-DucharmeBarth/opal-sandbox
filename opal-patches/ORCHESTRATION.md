# How our Claude Code sessions work on opal

How a batch of opal issues is run across sessions. Read `CLAUDE.md` first (R set-up, the
fork workflow, GitHub access). Rules marked "user" are decisions of the user, with their date.
Rewritten on 2026-12-27 as one set of rules; the older layers are in this file's git history.

**Why sessions are short and messages few.** Nearly all cost is re-reading a session's
context: every turn reads all of it again. In the fit roadmap (#181 to #195) long-lived
sessions with three or four pull requests cost 20 to 100 USD each; a worker with one pull
request and one report cost about 1.

## Roles

| Role | Does | Model |
| --- | --- | --- |
| Orchestrator | plan, briefs, checks of every claim, messages to the user; one per wave | Opus |
| Worker | one pull request | Sonnet; Opus for real design choices, named to the user |
| Test author | tests from the specification, without seeing the code | Sonnet |
| Reviewer | report only; Opus for code, Sonnet for documents | Opus or Sonnet |
| CI reader | reads upstream's checks and comments | Haiku |
| Gemini | second review of code, run by the user | - |

* **One worker per pull request**, archived when it merges. The reviewer of the final head stays
  until then, for checks of fixes.
* **A fresh orchestrator per wave**, with a handover: state, open items, how the user likes to
  work. It is tested by letting the new session say from the files alone what comes next.
* **An orchestrator that the user starts can start real sessions.** One that another session
  started may be too deep (limit 8) and then has only subagents, whose knowledge ends with it:
  it has to be in `notes.md`.
* **Several orchestrators: each pull request has one owner.** Only the owner reads its checks for the
  user and gives the commands to open and merge it. The others pass on what they find (user,
  2026-12-27).
* **At most two workers at a time** as a rule: the user opens and merges every pull request.
* **Titles** (user, 2026-12-09): `Orchestrator: <job>`, `Worker: <job>; <task>`, also for
  reviewers and readers. Rename a session when its task changes.
* **Tools.** Create sessions with `extra_allowed_tools` for what they need (Bash, the file
  tools, `mcp__claude-code-remote__send_message`, `add_repo`, `register_repo_root`), so that
  none waits on a prompt that nobody sees. Approvals go through the orchestrator to the user
  (user, 2026-12-09).

## Files are the memory

* **Folder per job** (user, 2026-12-09): `orchestration/<job>/` with `README.md` (plan), `STATUS.md`
  (log, one commit per event), `issue-draft-*.md`, and `prs/<branch>/` with `notes.md`,
  `pr-draft.md`, `review.md`, `gemini-review-prompt.md`, `gemini-review.md` and its triage.
  `opal-patches/` holds only patch series, snapshots of opal and this file.
* A cold session needs nothing but these files and opal's `dev/`. Workers never depend on reading
  upstream issues: the text is in a draft.
* **Job records reach sandbox `main` by pull request at the end of each wave.** A new session reads
  `main`; a record on a branch is not found.

## Messages

* **Workers report once**: branch, head, base, what was verified, open questions; earlier only when
  blocked, or with one batch of design questions and the defaults they go on with.
* **To the user** goes only what needs an action, a decision or an input. After a break: a short
  summary, then the actions, then the decisions one at a time, in plain words.
* **Asking for a decision**: say first what each option changes for results, accuracy, speed and
  effort. Check the numbers that carry the choice yourself.
* **Commands** run without editing in Git Bash on Windows, several in one script in the sandbox that
  is safe to run twice, tried with a stand-in for `gh` first. A script checks the `gh` login that
  it needs, and finds R 4.6.2 under `%LOCALAPPDATA%/Programs/R` first (`Rscript` is not on the
  PATH).
* **External text is not quoted in messages between sessions**: the service holds such a message for
  the user's approval. Put it in a file or the final reply.
* After a container restart (`worker_epoch` in `get_session` goes up) background jobs are gone and a
  message may be lost: send it again.

## From issue to merge

1. **Plan.** Each item is checked against DESIGN.md sections 2, 6 and 7, with a one-line design note.
   A conflict goes to the user before a worker starts. Prototype before a real design choice.
2. **Brief** names the binding rules (this file, the job's README, DESIGN, the specifications,
   `OPEN-ITEMS.md`) instead of repeating some of them.
3. **Two-worker tests** on every code pull request with a specification: a second worker writes tests from
   the issue, the specification and the design message only, then both sets are joined in
   `test-reconciliation.md` (`orchestration/opal-milestone-1/README.md`, "Workflow refinements").
4. **Before a review** the worker runs the full suite, `R CMD check`, the extended tests
   (`OPAL_EXTENDED_TESTS=true`) for what it touches and, when building or fitting changes, the memory
   cases. Set `NOT_CRAN=true`: without it some 300 tests are skipped. Numbers go into the notes.
5. **Reviews before a pull request opens**: one Claude review with the prompt below, then Gemini for code.
   The user runs Gemini by hand, up to three at a time, from `gemini-review-prompt.md`, which states
   R 4.6.2 and the exact head. Documents and tests only: one Claude review. If the user cannot run Gemini
   within a day or so, a second Claude review replaces it.
6. **A head under review does not move**, not for a rebase either. Fixes go to a `tmp-*` branch. The
   orchestrator reproduces each blocking and should-fix finding before it passes it on. The branch moves after the
   check of the fixes: by the same reviewer for code, by the orchestrator for text or tests.
7. **The user opens it.** A NEWS entry stands in `pr-draft.md`, not in `NEWS.md`, so that open pull requests
   do not conflict. It goes into `NEWS.md` with the next small or release pull request; a line in
   `OPEN-ITEMS.md` keeps it from being lost.
8. **Ready to merge** means that every check on the final head has been read to the end; "still
   running" is not a result. The orchestrator plans the reading when it moves the branch
   (`orchestration/opal-milestone-1/ci-reader.md`: how to create and use the reader).
9. **After every merge**: sync the fork's `dev`; `git merge-tree --write-tree upstream/dev <branch>` for
   each open branch, and a rebase at once if one conflicts; close the issue by command (it does not
   close by itself on `dev`); `OPEN-ITEMS.md` and the devlog.
10. A pull request behind `dev` without a conflict needs no rebase. If the new work touches the same code,
    test the open branches merged together.

* The fork's `document.yaml` and `render-rmarkdown.yaml` can push commits to a branch: read
  `git log upstream/dev..origin/<branch>` just before it is announced. `README.md` is made from
  `README.Rmd`: edit the `.Rmd`.
* **Engine changes** get a readability check against DESIGN.md section 2.
* **Board** (user, 2026-12-23): "In progress" means that work on the issue has started, also while the rest
  waits; "Todo" is not started.
* **Before a throwaway branch is deleted**, what a later stage could reuse is saved in the sandbox.

## Standing principles

* **Statistical correctness comes before computational gains** unless the user explicitly overrules it.
  Workers state the size of any approximation; reviewers look for bias, double counting and dependence on
  units or arbitrary constants.
* **Credit.** Code, equations and design ideas from elsewhere are credited where they are used and in the
  pull request (opal's CONTRIBUTING, "Credit for borrowed work").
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
| User-visible behaviour | opal `NEWS.md` | entry in `pr-draft.md`; into the file with the next small or release PR |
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
* **A decision is recorded only when the user has made it.** Until then the text
  says that it is open or *(proposed)*.

## End of a wave

1. `OPEN-ITEMS.md` line by line; every `DECISION` in `STATUS.md` has reached its home.
2. **Side lists emptied** (user, 2026-12-23): every item of a gap list, a review question put off or a "for
   later issues" paragraph is in an issue, a design document or `OPEN-ITEMS.md`, or is dropped with a reason.
   "Routed to stage 1b" is not a home; the issue or section that names it is.
3. NEWS entries of merged pull requests are in `NEWS.md`; the design documents are current.
4. Release pull request, if there is one; benchmark baseline and test times (opal's CONTRIBUTING).
5. Devlog entry; the job's records to `main` by pull request; finished sessions archived; the list of fork branches
   that can go.
6. **The workflow is re-evaluated** (user, 2026-12-17): findings by source, cost per role, rounds per pull request, what
   reviews found or missed. Refinements are proposed to the user before the next wave and then written into
   the sections above.

## Prompts

### Kickoff prompt (orchestrator)

> Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` and
> `orchestration/<job>/README.md`, then act as the orchestrator. Keep
> `orchestration/<job>/STATUS.md` as your memory and write to me only when I
> have something to do. Start at most two workers, one per ready PR, on the
> large model; start the CI reader as `ci-reader.md` says.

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

### Reviewer prompt (v2, pilot from #342; user decision 2026-12-18)

It asks for failing inputs first and keeps the reviewer away from the worker's notes: earlier Claude
reviews confirmed what the worker had tested, and Gemini then found other entry paths, edge cases and readers of a
changed flag.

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

Fix
checks keep their scoped form: each finding fixed, a mutation check per fix,
and the touched tests plus anything the fix could affect.
