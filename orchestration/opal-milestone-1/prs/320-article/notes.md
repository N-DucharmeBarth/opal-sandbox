# 320-article: notes

* Fork branch `320-article-named-outputs`, head 56e2d4c0, rebased on `upstream/dev` abd9c282. Two commits: the article, and the `n_cap` reference (R roxygen and man; parsed code identical to `dev`).
* Open with:

```bash
gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:320-article-named-outputs --no-maintainer-edit --title "The new-interface article shows the fit by name" --body-file orchestration/opal-milestone-1/prs/320-article/pr-draft.md
```

  Run from a checkout of the sandbox branch `claude/opal-milestone-1-320-final`. The body file starts with the title line; delete it in the editor if wanted.
* Second pass after #379: done (`replication/summary.md`).
* Fournier et al. 1998: title, volume and pages from Crossref (DOI 10.1139/f98-100); that the paper caps the effective sample size (at 1000) from a web search of the paper. The PDF was refused by the network, so it was not read.
