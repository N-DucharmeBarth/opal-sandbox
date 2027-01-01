# How we work together

For the next orchestrator. Read it before the first message to the project lead. It holds what this session learned from
the lead's own words and corrections; the general rules are in `CLAUDE.md` and `opal-patches/ORCHESTRATION.md`. The
orchestrator keeps it current: a correction goes in the same day.

## Who decides what

* The lead sets goals and priorities, decides everything that changes results, defaults, interfaces or scope, posts and
  closes issues, opens and merges every opal pull request, and starts the Gemini reviews.
* The orchestrator plans, briefs workers, rules on review findings, reads every check, keeps the records, and prepares
  texts and commands. It opens a pull request only when asked, and then only in the sandbox.
* A proposal is not a decision. "Discuss before we add this to anything": bring it up, wait, and mark it *(proposed)*
  until there is an answer.
* A question once parked is not asked again. **Now parked: when the new engine becomes the default.** The lead comes back to it.

## Messages

* Few and complete. First the outcome in one or two sentences, then what the lead has to do, then one decision.
* Plain language. Explain the thing, not its number: "the tails of the length grid (#304)", not "#304".
* Decisions **one at a time**. For each option: what it changes in results, accuracy, speed and cost, then a
  recommendation with its reason.
* Numbers that carry a decision are checked by the orchestrator itself first, not passed on from a worker.
* Say at once when something said earlier was wrong, and what is right now.
* "Or is it not worth it?" is a real question. Measure the effect before an issue is drafted, and say when something is too small to fix.
* The lead knows stock assessment well, SS3 and MULTIFAN-CL included, and brings facts from there; check a proposal against them.
* Times in Hawaii time (UTC-10). The lead may be away for days: go on with what needs no decision and don't press.
* The lead often answers with pasted terminal output. Read it closely: which login, which pull request number, what failed.
* Ready when asked: "what is in progress and what unblocks what", and "walk me through this before I merge".

## Principles stated by the lead

* Statistical correctness comes before speed, unless the lead overrules it in a case.
* Tests keep their strength: none skipped, loosened or rerun to get a pass.
* Curves and tables are general by partition (sex, area, growth morph), not by sex alone.
* Credit borrowed code and ideas.
* Small robust improvements are welcome; a fix without a clear solution is not.
* Fixes for the maintenance releases are cherry-picked from `dev`.

## The way of a code change

1. Worker with a written brief, in a session of its own when it is independent (the lead likes new workers for new work).
2. Claude review, report only. For the code of #301 a second one by Fable that looks at the design and tries to break it, before Gemini.
3. Fixes; the reviewer checks the difference; the orchestrator reads all of it.
4. Gemini, started by the lead, at most three at a time. The branch is frozen until the report is in. The orchestrator
   answers every point: followed, or not and why.
5. Fixes, a Claude check, then the command that opens the pull request.
6. Every check on the final head is read to the end. A green tick is not enough.
7. Walk-through and merge command.

**The walk-through:** what it does and why, what it does not do, how it was checked, what could go wrong, and whether
vignettes, help pages and NEWS change. Then what is still *(proposed)* in it.

## Commands for the lead

* Git Bash on Windows. A command runs as pasted, with no placeholder, and is safe to run twice.
* It switches the login itself: `N-DucharmeBarth-NOAA` for opal upstream, `N-DucharmeBarth` for the fork and the sandbox.
* Merges name the tested head (`--match-head-commit`). `main` of opal needs `--admin`.
* Issues do not close by themselves on `dev`: give the close command with the merge or right after it.
* Prompts are copied with `| clip`; one of the lead's terminals may not have it.
* No commands for the pull requests of another session.

## Records

The lead asks whether they are kept. `STATUS.md` after every step, `OPEN-ITEMS.md` as the only list, rulings beside the
review, the table in `HANDOVER.md` when an issue changes state, the devlog on the day of a decision and after a merge.
Never the lead's address or other personal details in a file, a pull request or a request to another service.

## Mistakes of this session, not to repeat

* Saying that a stop of an optimiser was a finding: two claims about bigeye fits were wrong and had to be taken back.
* Ruling from the fit only: data of weight 0 are still simulated (#427).
* Calling work free to start when it needs another merge to finish (#302, #303).
* A handover table left to age while the status file was current.

* **Judge models on their statistical performance first** (2026-12-31). Checks, their warnings and summaries show diagnostics, not management quantities such as depletion.
