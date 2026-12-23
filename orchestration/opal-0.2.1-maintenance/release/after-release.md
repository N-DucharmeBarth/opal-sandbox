# After the release PR: user commands (opal 0.2.1)

All commands run in the user's terminal after `unset GITHUB_TOKEN` and
`gh auth login` as `N-DucharmeBarth-NOAA` (see CLAUDE.md). The fork branch
`release-0.2.1` is pushed and the sandbox files are on branch
`claude/opal-0.2.1-maintenance-release`.

## (a) Open the PR into `main`

Fetch the PR text (the first line of `pr-draft-main.md` is the title, then a
blank line, then the body) and open the PR:

```bash
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-0.2.1-maintenance/release/pr-draft-main.md?ref=claude/opal-0.2.1-maintenance-release" > /tmp/opal-0.2.1-pr.md && tail -n +3 /tmp/opal-0.2.1-pr.md > /tmp/opal-0.2.1-pr-body.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base main --head N-DucharmeBarth:release-0.2.1 --no-maintainer-edit --title "opal 0.2.1: maintenance release" --body-file /tmp/opal-0.2.1-pr-body.md
```

If `gh api` cannot read the sandbox with that login, copy the body from the
sandbox checkout's `pr-draft-main.md` (everything after line 2) into
`/tmp/opal-0.2.1-pr-body.md` and run only the `gh pr create` part.

CI on a PR into `main` runs the full set (R CMD check, benchmark, selftest).
Wait for it, request the Copilot review if wanted, then merge with a merge
commit (not squash: the cherry-picked merge commits and `git cherry-pick -x`
trailers stay as they are).

## (b) After the merge: tag v0.2.1 and create the GitHub release

Run right after merging. The tag goes on the PR's merge commit (read from
the GitHub API once and used for both the check and the release), not on
`main`'s tip: a bot commit ("Update documentation" or "Re-build changed
documents", from `document.yaml` / `render-rmarkdown.yaml`) may land on
`main` after the merge, and that is harmless. First, check the commit:

```bash
sha=$(gh api "repos/N-DucharmeBarth-NOAA/opal/pulls?state=closed&base=main&head=N-DucharmeBarth:release-0.2.1" --jq '.[0].merge_commit_sha') && gh api "repos/N-DucharmeBarth-NOAA/opal/commits/$sha" --jq '.sha + "  " + (.commit.message | split("\n")[0])'
```

It should print a "Merge pull request #<n> from N-DucharmeBarth/release-0.2.1"
line. Then, in the same terminal (so `$sha` is still set), create the tag and
release on that commit:

```bash
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-0.2.1-maintenance/release/release-notes.md?ref=claude/opal-0.2.1-maintenance-release" > /tmp/opal-0.2.1-release-notes.md && gh release create v0.2.1 --repo N-DucharmeBarth-NOAA/opal --target "$sha" --title "opal 0.2.1" --notes-file /tmp/opal-0.2.1-release-notes.md
```

Or both steps in one chain, to be safe against a new terminal:

```bash
sha=$(gh api "repos/N-DucharmeBarth-NOAA/opal/pulls?state=closed&base=main&head=N-DucharmeBarth:release-0.2.1" --jq '.[0].merge_commit_sha') && gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-0.2.1-maintenance/release/release-notes.md?ref=claude/opal-0.2.1-maintenance-release" > /tmp/opal-0.2.1-release-notes.md && gh release create v0.2.1 --repo N-DucharmeBarth-NOAA/opal --target "$sha" --title "opal 0.2.1" --notes-file /tmp/opal-0.2.1-release-notes.md
```

Then check that the release pkgdown site rebuilt from `main` and that
`remotes::install_github("N-DucharmeBarth-NOAA/opal@v0.2.1")` installs.

## (c) Bring `main` back into `dev`

The merge commit exists only on `main`, and `dev` must contain it so that
the next release PR is clean. **Orchestrator only** (it runs in a Claude session's clone at
`/home/user/opal` and pushes to the fork, which the user's login cannot do):
the orchestrator prepares the fork branch `main-into-dev-0.2.1` after the
release PR is merged (only when told). For reference, the commands:

```bash
cd /home/user/opal && git fetch upstream main dev && git checkout -b main-into-dev-0.2.1 upstream/dev && git merge --no-ff upstream/main -m "Merge main (opal 0.2.1) into dev"
```

**User**: once the orchestrator reports the branch is pushed, open the PR
into `dev` and merge it with a merge commit:

```bash
gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:main-into-dev-0.2.1 --no-maintainer-edit --title "Merge main (opal 0.2.1) into dev" --body "Brings the 0.2.1 release commit (version 0.2.1 and the 0.2.1 NEWS section) from main into dev. Merge with a merge commit."
```

Expected result (dry run on 2026-12-13, `upstream/dev` f322e38 + `release-0.2.1`
e433a95): **one conflict**, in `vignettes/opakapaka-fit-review.qmd` (about
line 131): #275 is on both sides, and the release changed the same hunk again
(the jitter count generated from the starts object). It is the only
conflict: `DESCRIPTION` (0.2.1), `NEWS.md` (the `# opal 0.2.1` section),
`README.Rmd` and `README.md` (0.2.1 as the current release) merge cleanly.
After the merge stops on it, resolve with main's version, verify, then push:

```bash
cd /home/user/opal && git checkout --theirs vignettes/opakapaka-fit-review.qmd && git add vignettes/opakapaka-fit-review.qmd && git diff --name-only --diff-filter=U && git commit --no-edit && git push origin main-into-dev-0.2.1
```

(The `git diff` must print nothing. If the merge reports no conflict, just `git push origin main-into-dev-0.2.1`.) If a `dev` PR has changed the article
since, edit the hunk by hand instead: keep `"The ", n_run, " starts (the
default and ", n_run - 1L, " jitters) end in "` and dev's other changes. If a
milestone 1 PR has added a version bump or a new top section in NEWS by then,
`DESCRIPTION` and the top of `NEWS.md` will also conflict: keep dev's version
line if it is higher than 0.2.1, otherwise 0.2.1, and keep both NEWS sections,
with `# opal 0.2.1` directly above `# opal 0.2.0` and dev's new section above
it.

After the user merges the PR into `dev`, fast-forward the fork's `dev`
(orchestrator; never `main`):

```bash
cd /home/user/opal && git fetch upstream dev && git push origin upstream/dev:refs/heads/dev
```
