# Commands for the user, release 0.2.4

**Replaced on 2026-12-24** by one script, `orchestration/opal-milestone-1/schedule/release-0.2.4.sh` on the branch claude/opal-milestone-1-orchestrator. Do not run steps 1 to 4 as well.

In one terminal, in this order. `gh` is logged in as N-DucharmeBarth-NOAA; in a Codespace run `unset GITHUB_TOKEN && gh auth login` first. Git Bash on Windows works.

**1. Update the text of pull request 392.** The text is final for 1fe78a25; the command stops if a placeholder is left.

```bash
curl -fsSL https://raw.githubusercontent.com/N-DucharmeBarth/opal-sandbox/claude/opal-0.2.4-orchestrator/orchestration/opal-0.2.4-maintenance/release/pr-draft.md | tail -n +3 > pr-0.2.4.md && ! grep -nE '@[A-Z0-9]+@' pr-0.2.4.md && gh api -X PATCH repos/N-DucharmeBarth-NOAA/opal/pulls/392 -F body=@pr-0.2.4.md --jq .html_url
```

**2. Wait for CI** (look at it on the pull request; the orchestrator cannot read it), then merge **with a merge commit**, not squash:

```bash
gh pr merge N-DucharmeBarth:release-0.2.4 --repo N-DucharmeBarth-NOAA/opal --merge
```

**3. Tag and GitHub release.** It takes the merge commit of step 2, and stops if that does not have version 0.2.4. The notes are the 0.2.4 part of NEWS and a "Known problem" section on the start values of `opal_mcmc()`.

```bash
SHA=$(gh api "repos/N-DucharmeBarth-NOAA/opal/pulls?state=closed&base=main&head=N-DucharmeBarth:release-0.2.4" --jq '.[0].merge_commit_sha') && curl -fsSL "https://raw.githubusercontent.com/N-DucharmeBarth-NOAA/opal/$SHA/DESCRIPTION" | grep -q "^Version: 0.2.4" && curl -fsSL "https://raw.githubusercontent.com/N-DucharmeBarth-NOAA/opal/$SHA/NEWS.md" | awk '/^# opal /{n++} n==1' | tail -n +2 > notes-0.2.4.md && curl -fsSL https://raw.githubusercontent.com/N-DucharmeBarth/opal-sandbox/claude/opal-0.2.4-orchestrator/orchestration/opal-0.2.4-maintenance/release/known-problem.md >> notes-0.2.4.md && gh release create v0.2.4 --repo N-DucharmeBarth-NOAA/opal --target "$SHA" --title "opal 0.2.4" --notes-file notes-0.2.4.md
```

**4. Close #338, #393 and the milestone.** First look at what is still open in it:

```bash
gh issue list --repo N-DucharmeBarth-NOAA/opal --milestone "0.2.4 maintenance" --state open
```

```bash
gh issue close 338 --repo N-DucharmeBarth-NOAA/opal --comment "Released in 0.2.4."
```

```bash
gh issue close 393 --repo N-DucharmeBarth-NOAA/opal --comment "Fixed in 0.2.4."
```

```bash
gh api -X PATCH repos/N-DucharmeBarth-NOAA/opal/milestones/6 -f state=closed
```

**5. Bring 0.2.4 back into `dev`**: the command follows when the branch `main-into-dev-0.2.4` is ready. It is made from the merge commit of step 2.
