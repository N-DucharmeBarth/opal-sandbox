# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

Not yet: each block appears here when its checks are read and its comments are answered.

* Records, opal-sandbox 42: ready (command below).
* 448 (import), 449 (catchability, #302), 450 (follow-ups): checks running, 448 since 9:05 again.
* 442 (ages from 0, #360, #435): up to date at fa4c2822, checks running since 9:35; text to refresh, three answers to Copilot ready.
* To open after 448 and 450: #361 (key `361`, d59695dd) and the profile plots (key `plots`, d8937e57, ready).

```bash
gh auth switch --user N-DucharmeBarth && gh pr checks 42 --repo N-DucharmeBarth/opal-sandbox && gh pr merge 42 --repo N-DucharmeBarth/opal-sandbox --merge --match-head-commit 6df9d5680e380d56a73425f23b85a24e1442f8fc
```

## 2. Gemini reviews to start

None ready yet.

## 3. Decisions

1. **Residuals in models with random recruitment (#312): what does `opal_osa()` do by default?** Without random effects nothing changes: exact, in seconds. With them (`prs/312-osa/alternatives.md`):

| | Exact, one step ahead | One draw of the random effects, then residuals |
|---|---|---|
| Time: Opakapaka / IO yellowfin / WCPO bigeye | 1 to 1.5 h / 1 to 3 weeks / 1 to 3 weeks (weeks estimated) | 10 s / 2 min / 5 to 10 min |
| True model called wrong (should be 5%): index, compositions | 5.5%, 5.0% | 7.0%, 6.0% |
| Finds an index error twice as large as assumed | 91% | 83% |
| Finds compositions that scatter too much | 84% | 82% |
| **Finds catchability that grows 6% a year** | **65%** | **14%** |

   (a) exact, which stops with the expected time above a limit; (b) the draw, the exact one on request, also for chosen fleets or years; (c) the draw for compositions, exact for indices: 10 min on Opakapaka, a day or more for the large models. The exact one can be made about 8 times faster with work (kept Hessian, 3 cores). *Recommended: (b), with the drawn deviations shown beside it and a plain sentence that a drift in an index needs the exact ones.*
2. **Mean size over time** (pictures sent): is it what you meant? Names proposed: `plot_mean_size()` and the table `get_mean_size_fit()`.
3. **The two articles** on the new engine, revised after the review (`prs/new-engine-article/new-engine.html`, `moving-to-new-engine.html`): tone, length, and two articles instead of one?
4. **Bars of `plot_cpue()`:** 95% instead of one standard deviation, as in the new plot of mean sizes, with a line that says so (my ruling; say if you would rather keep 1 SD).
