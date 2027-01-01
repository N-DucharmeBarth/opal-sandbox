# Walk-through for the merge of 445, benchmarks (head d60d0906)

- **What:** 17 benchmark cases measure the new engine beside today's, on the same models: set-up, build, objective, gradient, fit, report. Three of them run on every pull request.
- **Why:** so that a change that makes the new engine slower is seen before it is merged.
- **Not:** no code of the package changes, no result changes.
- **New reference for the memory of setting up Opakapaka:** it had grown by 9.5% in small steps with checks that were wanted (limit 10%); its time had not grown. 442 and the import need this.
- **Cost:** the timing job takes longer, about 20 to 32% of the check time.
- **Checked:** reviewer, six runs on hosted machines, equal code passes.
- **Could go wrong:** the build of a model is still not timed on pull requests; memory of a new case can differ by about 10% between GitHub's machines (limit 20%).
- **Docs:** CONTRIBUTING only.
- Closes nothing; part of #301.
