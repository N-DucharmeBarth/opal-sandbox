# Commands for the user, release 0.2.4

In a terminal where `gh auth login` is done as N-DucharmeBarth-NOAA (`unset GITHUB_TOKEN` first in a Codespace).

1. Open the release pull request (after the Gemini review and its fixes):

```bash
curl -fsSL https://raw.githubusercontent.com/N-DucharmeBarth/opal-sandbox/claude/opal-0.2.4-orchestrator/orchestration/opal-0.2.4-maintenance/release/pr-draft.md | tail -n +3 > pr-0.2.4.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base main --head N-DucharmeBarth:release-0.2.4 --no-maintainer-edit --title "opal 0.2.4" --body-file pr-0.2.4.md
```

2. When CI is green, merge with a merge commit (not squash).

3. Create the release: the command follows once the merge commit is known.
