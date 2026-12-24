# 320-article: notes

* Fork branch `320-article-named-outputs`, head e7253c24, from `upstream/dev` 59bd47ab. One file.
* Open with:

```bash
gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:320-article-named-outputs --no-maintainer-edit --title "The new-interface article shows the fit by name" --body-file orchestration/opal-milestone-1/prs/320-article/pr-draft.md
```

  Run from a checkout of the sandbox branch `claude/opal-milestone-1-320-final`. The body file starts with the title line; delete it in the editor if wanted.
* Left alone on purpose: the sentence "the default is no adjustment (all ones)" (#379, separate PR).
* Second pass after #379: `OPAL_LIB` with the new `dev`, rerun `replication/*/scripts` for what `init_from()`, bias adjustments and moved priors touch, then `replication/named-outputs.R <case>`.
