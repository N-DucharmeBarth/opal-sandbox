# Review of PR #207: weekly all-branch development report

PR: N-DucharmeBarth-NOAA/opal#207, branch `weekly-dev-report` @ `1028646`,
base `dev`. Files: `.github/scripts/weekly-dev-report.py` (+923) and
`.github/workflows/weekly-dev-report.yaml` (+88).

How this review was done: the code was read in full and the base-commit bug
below was confirmed with `git` against upstream `dev` (`a01ff39`). The script
itself was not run (the reviewing session's permission check refused to run
it), so nothing here depends on its output.

Overall the PR is in good shape: inputs reach the shell through environment
variables, not `${{ }}` interpolation; standard library only; narrow
permissions; GitHub API failures degrade to a warning; the cron comment's
time zones are right. The items below are ordered by importance. Items 1-3
should be fixed before merging; 4-10 are improvements.

---

## 1. Bug: the diff base can be a PR-branch commit, so merged work goes missing

**Where:** `collect_branch_metrics()`, the primary-branch base (lines 237-240)
and `before_base` for other branches (lines 265-268).

```python
base_sha = (
    run_git(["rev-list", "-n", "1", f"--before={since_ts}", ref, "--"], check=False)
    or None
)
```

`git rev-list -n 1 --before=<since> <ref>` walks every parent, newest
committer date first, and returns the newest commit dated before the window.
When a PR merged during the week has commits dated before the window starts
(the usual case), that commit is on the PR's side branch, not on `dev`'s
main line. The diff then runs from inside that PR, so the PR's own changes
are treated as already present.

**Evidence (upstream `dev` = `a01ff39`):**

| `--since` | Returned now | Should be (`--first-parent`) |
| --- | --- | --- |
| `2026-12-05T03:20:00Z` | `a4c4ebf` (#195's PR commit) | `f5698b4` (merge of #189) |
| `2026-12-05T05:20:00Z` | `323b565` (#181's PR commit) | `f47eb4b` (merge of #202) |
| `2026-12-05T06:00:00Z` | `8ec4686` (#182's PR commit) | `ca00631` (merge of #204) |

In each case `merge-base --is-ancestor <returned> <first-parent>` is false:
the returned base is not on `dev`'s first-parent line.

**Effect:** "Files changed", "Lines added / deleted", "Code Diff by Category",
"R Source Changes" and the "NEWS.md additions" for `dev` leave out the PRs
whose commits predate the window. The compare link in the report header
points at the same wrong range. With merge-commit PRs (how opal merges) this
happens almost every week.

**Fix:** walk the first-parent line only, in both places:

```python
# primary branch
base_sha = (
    run_git(
        ["rev-list", "--first-parent", "-n", "1", f"--before={since_ts}", ref, "--"],
        check=False,
    )
    or None
)
```

```python
# other branches (before_base)
before_base = (
    run_git(
        ["rev-list", "--first-parent", "-n", "1", f"--before={since_ts}", ref, "--"],
        check=False,
    )
    or None
)
```

Keep the existing `merge-base --is-ancestor` choice between `mb` and
`before_base`; it is still right once `before_base` is on the first-parent
line.

**Check after the fix:** for each `--since` in the table above, the base the
script uses (shown in the report's "Scope" line as `base..head`) must be the
right-hand commit. A one-line check of the same logic:

```bash
git rev-list --first-parent -n 1 --before=2026-12-05T03:20:00Z origin/dev   # expect f5698b4...
```

## 2. The report artifact is lost when posting fails

**Where:** workflow, step "Upload report artifact".

The upload runs only if "Generate and post report" succeeds. A failure while
posting (Discussions turned off mid-week, a GraphQL error, a permissions
change) fails that step after the Markdown file was written, and the report
is lost with it.

**Fix:** upload regardless:

```yaml
      - name: Upload report artifact
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: weekly-dev-report
          path: weekly-dev-report.md
          retention-days: 30
          if-no-files-found: warn
```

Alternatively split generation and posting into two steps, with the upload
between them.

## 3. A manual run posts to the Discussion by default

**Where:** workflow, `workflow_dispatch.inputs.post_discussion` (`default: true`).

A trial run from the Actions tab writes a public comment, which every
subscriber is emailed. Testing should be safe by default; scheduled runs
already post through `github.event_name == 'schedule'`.

**Fix:** `default: false`, and say so in the description, e.g.
`'Post the report as a comment on the rolling GitHub Discussion (scheduled runs always post)'`.

## 4. The schedule needs the workflow on `main`

The PR targets `dev`, and GitHub only fires `schedule:` from the default
branch (`main`), as the file's own comment says. No weekly report appears
until `dev` is next merged into `main`. If reports are wanted sooner, merge
this change into `main` as well (or target `main`). No code change; decide and
note it in the PR text.

## 5. A failed GitHub API call reads as "no activity"

**Where:** `main()`, the `except urllib.error.URLError` branch.

On an API failure the issue and PR lists are emptied, and the report then says
"No pull request activity in this period" / "No issue activity in this
period", which is wrong rather than unknown.

**Fix:** carry a flag, e.g. `gh_data["error"] = str(exc)`, and in
`render_markdown()` print one line instead of the PR and issue sections:
`_GitHub API unavailable (<error>); pull requests and issues not reported._`.
Also exclude this case from the "No new commits, issues, or pull requests"
early return.

## 6. A misspelled `primary_branch` is silently replaced

**Where:** `collect_branch_metrics()`, lines 201-202.

If `primary_branch` is not a remote branch, the most recently committed branch
is used instead, without a word; the whole report is then about the wrong
branch.

**Fix:** fail clearly:

```python
if primary_branch not in branch_map:
    raise SystemExit(
        f"Primary branch {primary_branch!r} not found among remote branches: "
        + ", ".join(sorted(branch_map))
    )
```

## 7. Truncation can break the comment's Markdown

**Where:** `post_to_rolling_discussion()`, `body_md[:max_len]`.

Cutting at a character count can split a line, a link or the `<details>`
block of the NEWS section; an unclosed `<details>` swallows the rest of the
comment, including the truncation note.

**Fix:** drop the NEWS block first, then cut at a line boundary:

```python
if len(body_md) > max_len:
    body_md = re.sub(r"\n<details>.*?</details>\n", "\n", body_md, flags=re.S)
if len(body_md) > max_len:
    body_md = body_md[: body_md.rfind("\n", 0, max_len)]
    body_md += (
        "\n\n---\n_Report truncated to fit GitHub's comment size limit; "
        "see the workflow run artifact for the full Markdown file._\n"
    )
```

## 8. `@name` in titles, subjects and NEWS lines notifies people every week

**Where:** `render_markdown()`: PR and issue titles, branch commit subjects,
NEWS lines are inserted verbatim.

A title or commit subject containing `@someone` (or a team) mentions them in
each weekly comment; NEWS entries often credit people with `@handle`.

**Fix:** neutralise mentions in all free text before rendering, e.g.

```python
def no_mention(text: str) -> str:
    # A zero-width space after "@" keeps the text readable but stops the mention.
    return re.sub(r"@(?=[A-Za-z0-9])", "@​", text)
```

and apply it to `pr["title"]`, `iss["title"]`, `latest_subject` and each NEWS
line.

Related, no fix needed but worth knowing: each `#123` link in a Discussion
comment adds a "mentioned this" entry to that issue's or PR's timeline, so
every listed item gets one timeline event per weekly report.

## 9. The weekly window drifts with the run's start time

`--since` defaults to `now - 7 days`. Scheduled runs often start minutes to an
hour late, by a different amount each week, so consecutive windows overlap or
leave gaps of that size. Optional fix: for scheduled runs, anchor the window to
the scheduled time, e.g. `since = most recent Sunday 10:00 UTC - 7 days`, and
keep `now - 7 days` for manual runs.

## 10. Minor

* The "Fetch all remote branches" step repeats what `actions/checkout` with
  `fetch-depth: 0` already fetches. Harmless; can go.
* Branches that live only in forks (e.g. the fit roadmap's PR branches) do not
  appear in the branch tables; their PRs do. Worth a sentence in the report's
  "Scope" line or the PR text.
* Commit counts use committer dates, so rebased or amended commits count in
  the week they were rewritten. Fine for a summary; worth a footnote.

---

## Acceptance checks for the fixed PR

1. `python3 .github/scripts/weekly-dev-report.py --since 2026-12-05T03:20:00Z`
   (no `--post-discussion`, run in a full clone with all branches fetched):
   the "Scope" line shows `f5698b4..<dev head>`, and #195's files
   (`R/opal-fit.R`, `R/opal-lifecycle.R`, `tests/testthat/test-fit-verbose.R`)
   appear in the category table and the R source list.
2. The same with `--primary-branch does-not-exist` exits with the new error.
3. With `GITHUB_TOKEN` unset and the network blocked for `api.github.com`, the
   report says the GitHub API was unavailable rather than "no activity".
4. A `workflow_dispatch` run with default inputs posts nothing and uploads the
   artifact; a run with `post_discussion: true` posts one comment.
5. Forcing a posting failure (e.g. a non-existent `--discussion-number`) still
   uploads the artifact.

---
_Generated by [Claude Code](https://claude.ai/code)_
