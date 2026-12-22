# Development log

A running record of what was done, decided and learned, so that a new
session or collaborator can pick up without re-deriving it. It complements
`STATUS.md` files (current state) and `NEWS` (user-facing changes): link to
those instead of repeating them.

## Layout

```
devlog/
  README.md        this file
  INDEX.md         generated, never hand-edited (build-index.py)
  build-index.py   standard-library Python 3 generator
  nico/ phil/ darcy/   one folder per developer handle
    YYYY-MM-DD-<slug>.md   one file per entry
```

An entry is never edited by anyone but its author after the fact.

## Entry template

```markdown
---
date: 2026-12-08
author: nico                 # handle of the responsible human
agent: orchestrator          # human, orchestrator, ...
session: https://claude.ai/code/session_...   # optional
topics: [release, ci]        # short lowercase tags
issues: [199]                # opal issue numbers; may be []
prs: [218]                   # opal PR numbers; may be []
title: One-line title
---

## What happened
## Decisions (and why)
## Gotchas / lessons
## Open threads
```

15-40 lines. No secrets, tokens, email addresses or personal details.

## Who writes

* Orchestrators: on the day of a user decision, after every merge, and at the
  end of a wave.
* Workers: no entries; their notes stay in `opal-patches/<topic>/prs/`.
* Humans: whenever they like.

## Reading protocol

Every session reads `devlog/README.md` and `devlog/INDEX.md` first, then the
full entries from the last ~14 days plus older ones whose topics match its
task.

## Publishing

Sessions may push NEW files under `devlog/<handle>/` directly to `main`, and
nothing else there. From a clean checkout of `origin/main` (e.g. a separate
`git worktree`), add only the entry, then:

```bash
git commit -m "devlog: <handle> <slug>" && git push origin HEAD:main
```

On rejection: `git fetch origin main && git rebase origin/main`, then push
again (entries are new files, so there are no conflicts). Never edit or
delete another author's entry.

## Index and retrieval

`.github/workflows/devlog-index.yaml` runs `build-index.py` on pushes to
`main` that touch `devlog/**/*.md` and commits `INDEX.md` if it changed
(`[skip ci]`). The index has one line per entry, newest first: date, handle,
title (linked), topics, issues and PRs.

RAG later: each entry's front matter is its chunk metadata. Until the index
is too long to read at once (~300+ entries), index + grep is the retrieval
method.
