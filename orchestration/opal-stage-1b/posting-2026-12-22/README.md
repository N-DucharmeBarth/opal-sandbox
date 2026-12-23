# Posting kit, 2026-12-22: the held stage 1b batch

Replaces round 1 and round 2 of `orchestration/opal-milestone-1/posting-2026-12-20/` for the stage 1b part. The user runs `post-1b-batch.sh`; no session posts.

Command (Codespace: `unset GITHUB_TOKEN`, `gh auth login`, `gh auth refresh -s project` first):

```bash
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b/posting-2026-12-22/post-1b-batch.sh?ref=claude/opal-stage-1b-orchestrator" > post-1b-batch.sh && bash post-1b-batch.sh
```

The script fetches and checks everything first, then creates the issues, then the comments. After a failure, run the same command again: existing issues (by title) and comments (by a hidden marker) are skipped. The last line prints the numbers.

## Issues

| Key | File | Labels | Milestone | Dates on project 1 (proposed here) |
|---|---|---|---|---|
| N3 | `issue-N3-min-age.md` | `stage: 1b`, `enhancement` | Stage 1b: new engine | 2027-01-04 to 01-13 (before #298) |
| N1 | `issue-N1-recruitment-deviation-map.md` | same | same | 2027-01-27 to 02-10 (after #300; before #309) |
| N1b | `issue-N1b-deviation-window.md` | same | same | 2027-02-08 to 02-12 (cut first if late) |
| N2 | `issue-N2-opal-simulate.md` | same | same | 2027-02-01 to 02-12 (with #312) |
| D5 | `issue-D5-zero-count-cells.md` | same | same | 2027-01-20 to 01-29 (inside #300) |
| D4 | `issue-D4-mcmc-without-bounds.md` | `enhancement` | none | none |
| D7 | `issue-D7-prior-machinery.md` | `enhancement` | none | none |

D4 and D7 get no milestone and no stage label: `report-part2.md` §2 and §5 place them after the cap and after stage 1b. All seven get Status Todo and Kind work; the five 1b ones also Stage 1b.

## Comments

#296, #298, #299, #300, #301, #305, #307, #308, #309, #312, #314, #340, #351, #352 (14). #320's was posted with wave 3.

## Changes to the texts since 2026-12-20

* `{{D35}}` is #356 and `{{D2}}` is #359 (posted in the 0.2.4 wave); N1 names #358 and #359.
* #351: the acceptance for the penalty scale is now Kim's (2026) set of checks: prior-only run, simulation-based calibration (SBC), divergences and tree depth, at two or more penalty scales. SBC draws the true values from the realised prior, because the penalty is part of the density (this session's reading, not a statement of the paper).
* D4: why R-hat and effective sample size are not enough; the same checks in the acceptance; tree-depth saturation reported; a warning on bounded uniform priors.
* D7: stated against realised prior, an SBC function (items 5 and 6) and their acceptance; Kim and Neubauer (2025).
* N1: centred or scaled deviations under MCMC are tested together with the cap.

## Checked

`bash -n`; run against a stub `gh` that applies the script's `--jq` filters to made-up JSON: a full run, a stop at the fourth issue and at the comment on #309, each followed by a re-run without duplicates; no placeholder left. Not run against GitHub. This session cannot read upstream issues, so it did not check whether one of the seven was posted by hand meanwhile (the script would reuse one with the same title).
