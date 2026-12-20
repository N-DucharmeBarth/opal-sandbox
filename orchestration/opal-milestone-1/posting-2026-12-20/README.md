# Posting kit, 2026-12-20: new opal issues, issue comments and three PRs

> **Wave plan of 2026-12-20 (supersedes round 1 / round 2 below).** The user split the posting into three parts:
> 1. `wave3-wrap.sh`: opens the three reviewed PRs, posts `comment-320.md`, moves #351 and #352 to "Stage 1b: new engine".
> 2. `maintenance.sh`: creates the "0.2.4 maintenance" milestone, posts D35, D36, D6 and D2 into it (`{{N1}}` becomes a plain "to be posted" phrase), and moves #338 and #349 there.
> 3. Held for stage 1b planning: N1, N1b, N2, N3, D5, D4, D7 and every comment (including #340, which names N1, N1b, D2 and D4). `round1.sh` and round 2 will be regenerated for that batch; do not run them now.

Everything here gets posted to `N-DucharmeBarth-NOAA/opal` by the user, from
their own terminal. No session posts anything. Each file has the title on
line 1 (`# <title>`, or `# comment on #NNN` for a comment), a blank line 2
and the body from line 3. References to issues that do not exist yet are
placeholders (`{{N1}}`, `{{D35}}`, ...). The commands below replace them
with real numbers.

Sources:

* handover review, part 2: `claude/opal-milestone-1-handover-review` @ 6f4f6ee
  (`issue-drafts-part2.md`, `proposed-refreshes.md`, `report-part2.md` §2, §5-7);
* engine-study drafts 2-7: `claude/opal-engine-study`;
* milestone 1 drafts 35 and 36, from this branch;
* PR drafts: `orchestration/opal-milestone-1/prs/<branch>/pr-draft.md` on each
  worker's sandbox branch (`claude/opal-milestone-1-<branch>`). They are
  not on this branch, so the commands fetch them from those branches.

## Items

Milestone numbers: 1 = "Configuration contract and stage 1a", 4 = "Stage 1b: new engine".

| File | Kind | Target | Summary |
|---|---|---|---|
| `issue-N3-min-age.md` | new issue (`$N3`) | milestone 4 | `opal_config(min_age = )`: the first age class can be age 0; must be settled before #298 |
| `issue-N1-recruitment-deviation-map.md` | new issue (`$N1`) | milestone 4 | Recruitment deviation map `rdev = M z` (per step, per year, fixed, tied); bias adjustment from the map; the reset to b = 1 with contract v7; deviations indexed by their spawning step |
| `issue-N1b-deviation-window.md` | new issue (`$N1b`) | milestone 4 | Find the end-of-series deviation window and treat it (estimate, fix, tie); after N1 |
| `issue-D35-simulate-random-effects.md` | new issue (`$D35`) | milestone 1 | Bug: `obj$simulate()` fails for every model with random recruitment deviations; two-block fix |
| `issue-D36-wcpo-bet-raw-inputs.md` | new issue (`$D36`) | milestone 1 | `get_data("wcpo_bet")` is not "ready for opal_model": documentation and error |
| `issue-N2-opal-simulate.md` | new issue (`$N2`) | milestone 4 | `opal_simulate()` and the full-likelihood build purpose; simulate and refit through the interface |
| `issue-D6-init-bias-adj-default.md` | new issue (`$D6`) | milestone 1 | An absent `init_bias_adj_a` defaults to 0, `bias_adj_y` to 1; make them agree |
| `issue-D2-bias-adjustment-by-mode.md` | new issue (`$D2`) | milestone 1 (orchestrator, 2026-12-20: decision 1 says "now") | Bias adjustment by estimation mode, the 0.2.x part: Methot-Taylor helper, setup message, warning for random-effect and MCMC fits |
| `issue-D5-zero-count-cells.md` | new issue (`$D5`) | milestone 4 | Skip zero-count composition cells for estimation builds (same objective, -12% to -25% tape); built in #300 |
| `issue-D4-mcmc-without-bounds.md` | new issue (`$D4`) | no milestone (see note 1) | `opal_mcmc()` without optimiser bounds, with proper priors and diagnostics; after #351 |
| `issue-D7-prior-machinery.md` | new issue (`$D7`) | no milestone (see note 1) | Prior sampling, pushforward, prior predictive checks, contraction; after D4 and D35 |
| `prs/337-followup/pr-draft.md` (branch `claude/opal-milestone-1-337-followup`) | PR from fork `337-followup` | milestone 1 | Selectivity outputs from the fit's record; diagnostics-forward articles (closes #337) |
| `prs/347-setup-start-messages/pr-draft.md` (branch `claude/opal-milestone-1-347-setup-start-messages`) | PR from fork `347-setup-start-messages` | milestone 1 | Non-finite start diagnosis, composition-sample check, message fixes, `years =` / `step_in_year =` (closes #347) |
| `prs/350-attach-retry/pr-draft.md` (branch `claude/opal-milestone-1-350-attach-retry`) | PR from fork `350-attach-retry` | milestone 1 | `opal_fit()` retries the final attach from the fitted random effects (closes #350) |
| (command only) | milestone change | #351, #352 to milestone 4 | |
| `comment-296.md` | comment | #296 | Phase 3 rules for ENGINE-SPEC (removal intervals, terminal record, lean taping, row-local observations, build purpose, ...), the seasonal mapping, the v7 bundle, deviation step, `min_age` |
| `comment-298.md` | comment | #298 | Setup also builds removal interval flags, the identity deviation map and the cap's bound; more test configurations |
| `comment-299.md` | comment | #299 | Scalar cap on F, terminal record, two-season test, test-only interval-owning removal, selectivity per event |
| `comment-300.md` | comment | #300 | Plain forms first, then lean forms and the zero-cell skip (D5), build purpose, one record per composition sample, the DM name |
| `comment-301.md` | comment | #301 | The object stores its configuration tables (hash includes them); `opal_update()` refuses on configured objects |
| `comment-305.md` | comment | #305 | Leaves stage 1b (decision 2); drop it from #306's and #296's lists |
| `comment-307.md` | comment | #307 | The reference harness compares reported quantities, not only objective and gradient |
| `comment-308.md` | comment | #308 | Seasonal import as `dt = 1` with pulses at `(s - 1) / n_season` (decision 6) |
| `comment-309.md` | comment | #309 | Dependencies add N1 (with the b = 1 reset), N2 and #352; OSA and simulation parity |
| `comment-312.md` | comment | #312 | OSA builds the full likelihood; names and calendar time from the stored configuration |
| `comment-314.md` | comment | #314 | Marginal Hessian from the Schur complement, finite differences as fallback |
| `comment-340.md` | comment | #340 | Engine draft 3 with every change of `proposed-refreshes.md` part A applied |
| `comment-351.md` | comment | #351 | Phase 3 result: the scalar cap on F; the four design choices; penalty scale settled here with an MCMC acceptance test (`proposed-refreshes.md` part B, 6f4f6ee) |
| `comment-352.md` | comment | #352 | Stage 1b, after #300 and before #309; proportion units under the default preset |

## Before you run anything

* `gh auth status` should show a login with the `project` scope (for
  `gh project item-add`); if not, `gh auth refresh -s project`. In a
  Codespace, `unset GITHUB_TOKEN` and `gh auth login` first.
* Run each block in a terminal whose current folder can take scratch files:
  the blocks write `f.md`, `body.md`, `pr.md` and `c.md` there.
* Each block runs in a subshell and stops at the first failed step
  (`|| exit 1`). If round 1 stops part-way, do not re-run the whole block:
  the issues before the failure exist already. Send the output back and the
  orchestrator gives the remaining lines.

## Round 1: create the issues and open the PRs

The same commands are in `round1.sh` (orchestrator, 2026-12-20): `gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/round1.sh?ref=claude/opal-milestone-1-orchestrator" > round1.sh && bash round1.sh`

Creates the 11 issues in dependency order (an issue is created after every
new issue it names), adds each to the project, opens the three PRs from the
fork (milestone 1, project), and moves #351 and #352 to "Stage 1b: new
engine". The last line prints the new numbers: paste it back to the
orchestrator.

```bash
(
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-N3-min-age.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > body.md && N3=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=4 --jq .number) && echo "N3 #$N3" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$N3" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-N1-recruitment-deviation-map.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > body.md && N1=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=4 --jq .number) && echo "N1 #$N1" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$N1" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-N1b-deviation-window.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N1}}/#$N1/g" > body.md && N1b=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=4 --jq .number) && echo "N1b #$N1b" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$N1b" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D35-simulate-random-effects.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > body.md && D35=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=1 --jq .number) && echo "D35 #$D35" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D35" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D36-wcpo-bet-raw-inputs.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > body.md && D36=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=1 --jq .number) && echo "D36 #$D36" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D36" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-N2-opal-simulate.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{D35}}/#$D35/g" > body.md && N2=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=4 --jq .number) && echo "N2 #$N2" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$N2" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D6-init-bias-adj-default.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N1}}/#$N1/g" > body.md && D6=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=1 --jq .number) && echo "D6 #$D6" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D6" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D2-bias-adjustment-by-mode.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{D6}}/#$D6/g" -e "s/{{N1}}/#$N1/g" > body.md && D2=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=1 --jq .number) && echo "D2 #$D2" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D2" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D5-zero-count-cells.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N2}}/#$N2/g" > body.md && D5=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md -F milestone=4 --jq .number) && echo "D5 #$D5" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D5" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D4-mcmc-without-bounds.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > body.md && D4=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md --jq .number) && echo "D4 #$D4" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D4" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/issue-D7-prior-machinery.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{D35}}/#$D35/g" -e "s/{{D4}}/#$D4/g" > body.md && D7=$(gh api repos/N-DucharmeBarth-NOAA/opal/issues -f title="$(head -1 f.md | sed 's/^# //')" -F body=@body.md --jq .number) && echo "D7 #$D7" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/issues/$D7" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/prs/337-followup/pr-draft.md?ref=claude/opal-milestone-1-337-followup" > pr.md && tail -n +3 pr.md > body.md && pr=$(gh api repos/N-DucharmeBarth-NOAA/opal/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:337-followup" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number) && echo "PR $pr" && gh issue edit "$pr" --repo N-DucharmeBarth-NOAA/opal --milestone "Configuration contract and stage 1a" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/pull/$pr" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/prs/347-setup-start-messages/pr-draft.md?ref=claude/opal-milestone-1-347-setup-start-messages" > pr.md && tail -n +3 pr.md > body.md && pr=$(gh api repos/N-DucharmeBarth-NOAA/opal/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:347-setup-start-messages" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number) && echo "PR $pr" && gh issue edit "$pr" --repo N-DucharmeBarth-NOAA/opal --milestone "Configuration contract and stage 1a" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/pull/$pr" || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/prs/350-attach-retry/pr-draft.md?ref=claude/opal-milestone-1-350-attach-retry" > pr.md && tail -n +3 pr.md > body.md && pr=$(gh api repos/N-DucharmeBarth-NOAA/opal/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:350-attach-retry" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number) && echo "PR $pr" && gh issue edit "$pr" --repo N-DucharmeBarth-NOAA/opal --milestone "Configuration contract and stage 1a" && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/N-DucharmeBarth-NOAA/opal/pull/$pr" || exit 1
gh issue edit 351 352 --repo N-DucharmeBarth-NOAA/opal --milestone "Stage 1b: new engine" || exit 1
echo "N3=$N3 N1=$N1 N1b=$N1b D35=$D35 D36=$D36 N2=$N2 D6=$D6 D2=$D2 D5=$D5 D4=$D4 D7=$D7"
)
```

## Round 2: comments

The first line holds `__` placeholders. **The orchestrator fills them in from
round 1's last line and gives you the completed block**; the block refuses to
run while a `__` is left.

```bash
(
N1=__ N1b=__ N2=__ N3=__ D2=__ D4=__ D5=__ D6=__ D7=__ D35=__ D36=__
case "$N1 $N1b $N2 $N3 $D2 $D4 $D5 $D6 $D7 $D35 $D36" in *__*) echo "Fill in the issue numbers from round 1 first."; exit 1;; esac
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-296.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N1}}/#$N1/g" -e "s/{{N3}}/#$N3/g" > c.md && gh issue comment 296 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-298.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N1}}/#$N1/g" > c.md && gh issue comment 298 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-299.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 299 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-300.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{D5}}/#$D5/g" > c.md && gh issue comment 300 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-301.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 301 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-305.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 305 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-307.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 307 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-308.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 308 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-309.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{N1}}/#$N1/g" -e "s/{{N2}}/#$N2/g" > c.md && gh issue comment 309 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-312.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 312 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-314.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 314 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-340.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md | sed -e "s/{{D2}}/#$D2/g" -e "s/{{D4}}/#$D4/g" -e "s/{{N1}}/#$N1/g" -e "s/{{N1b}}/#$N1b/g" > c.md && gh issue comment 340 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-351.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 351 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-20/comment-352.md?ref=claude/opal-milestone-1-orchestrator" > f.md && tail -n +3 f.md > c.md && gh issue comment 352 --repo N-DucharmeBarth-NOAA/opal --body-file c.md || exit 1
)
```

## Changes to the drafts beyond the title line and headers

Stripped everywhere: the first-line title became `# <title>`; the
"Milestone ..." lead lines of N1, N1b, N2 and N3 (the milestone is set by
the command; what else they said is kept, e.g. "After {{N1}}"); the bold
`**#NNN (...).**` lead of each comment paragraph; the `>` quote marks of
part B. Hard-wrapped paragraphs from the handover review and draft 35-36
were joined into one line per paragraph or list item (GitHub renders single
line breaks in issues and comments), with no change of words.

By decision (2026-12-20):

1. **Bias adjustment split** (decision 1).
   * D2: a new "Split" paragraph opens the proposal (the 0.2.x part here;
     the `init_bias_adj_a` default is D6; the reset to b = 1 comes with v7 in
     N1, from the deviation map). Proposal item 3 now warns without
     changing the values (it used to reset to 1); item 4 notes that N1 gives
     b = 0 to a deviation fixed at 0. The "Also fix: `init_bias_adj_a`"
     paragraph points to D6. Acceptance: the random-effect and MCMC fits
     warn and stay unchanged; no vignette numbers move.
   * D6: the mode rule is described as split, and the third proposal bullet
     says the D2 warning covers `init_bias_adj_a` and the reset comes with
     N1 (it said "warn and reset").
   * #340 comment: "(separate issue)" became `{{D2}}`, and A8's sentence names
     N1.
   * #309 comment: "the bias-adjustment issue" is no longer a dependency of
     #309. Only the reset changes stored fits, and it is part of N1, so the
     dependencies read "N1 (the deviation map, with the reset ...), N2 and
     #352".
2. **#305 leaves stage 1b**: `comment-305.md` already says so; no other draft
   contradicted it.
3. **MCMC without bounds after the cap**: D4's opening sentence now says
   "Scheduled after the harvest-rate cap (#351 ...)", and that #351's
   acceptance includes an unbounded MCMC run. Its dependency bullet names
   #351. In the #340 comment, item 5 names D4 "scheduled after the cap
   #351".
4. **#351 penalty scale**: part B of the 6f4f6ee version already says so.
   "Proposed milestone" became "Milestone", since round 1 moves #351.
5. **Spawning step**: N1 already says so. `comment-296.md` gains two
   items, (12) the deviation is indexed by its spawning step ({{N1}}) and (13)
   `min_age` ({{N3}}). `report-part2.md` §3 gives both to #296, but the
   comment did not list them.
6. **#308 mapping**: `comment-308.md` and `comment-296.md` (10) already say
   `dt = 1` with pulses at `(s - 1) / n_season`.

Other changes:

* Placeholders replace "N1", "engine draft 5", "draft 35", "engine-study
  draft 4" and similar in N1b, N2, D5, D7, and in the comments on #298, #300,
  #309 and #340. In the #340 comment, items 6 and 7 (from A4/A5) name
  {{N1b}} and {{N1}}.
* `comment-296.md` (11): "deviation map, bias adjustment by mode" became
  "the deviation map and bias adjustment by mode of {{N1}}".
* N2 and N3: "`design-amendments.md` 3 / 11" (a sandbox file) became "a
  proposed amendment to dev/DESIGN.md". N1: "behind the report's gate"
  became "behind the engine study's gate"; its lead line now reads "item 14 of
  the engine study's work plan".
* D5: the lead line says that the skip is built once, in #300, not in the
  0.2.0 engine (it offered a 0.2.x release as an alternative, which
  `report-part2.md` §4.3 rules out). After "The class guard stays as a
  second line of defence" one sentence says that in stage 1b the flag is
  #300's purpose argument, used by N2.
* `comment-352.md`: "Milestone ..." became "Moved to the milestone ...".
* There is one #351 comment, part B. The short #351 paragraph in
  `issue-drafts-part2.md` only summarises part B and is not posted.

## Notes

1. **Milestones.**
   * N1, N1b, N2, N3 and D5 go to stage 1b (`report-part2.md` §2, and
     §4.3 for D5).
   * D35, D36 and D6 go to milestone 1 (§6, "Now, to close milestone 1").
   * D4 and D7 get no milestone: §5 moves item 8 (MCMC without bounds) and
     item 16 (prior machinery) out of stage 1b, and they come after it.
   * D2 gets no milestone either. Decision 1 places it "now (0.2.x)", and
     §6 does not list it among the milestone 1 items. "0.2.3 maintenance"
     is not used: 0.2.3 is released and that milestone has no open issues.
     To put D2 in milestone 1 after round 1:
     `gh issue edit <D2 number> --repo N-DucharmeBarth-NOAA/opal --milestone "Configuration contract and stage 1a"`.
2. The engine study's `HANDOVER.md` says that the user "was posting" drafts
   2, 4 and 5 on 2026-12-19, with no number recorded. The issue snapshot of
   2026-12-20 09:30Z (`stage-1b-issues.md`, highest issue #352) lists none
   of them, so they are created here. If one was posted after 09:30Z,
   replace its line in round 1 with `D2=<its number>` (or D4, D5).
3. The commands set the milestone with `-F milestone=<n>` rather than `-f`:
   the API wants an integer, and `-f` would send a string.
