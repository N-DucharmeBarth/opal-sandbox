# Review of the article on the new engine: usability and readability

**Asked for by the project lead, 2027-01-01:** a reviewer goes over the new article for (a) the usability of the new functionality, with suggestions for fixes of the code that remove awkwardness for the user, and (b) the flow and readability of the article.

Orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa. You work in a session of your own. Report only: change no code of opal and push nothing to its repositories. The article's brief is `brief.md` in this folder; its worker is another session.

## Part (a), now: use it, before you read the article

Be an assessment scientist who knows Stock Synthesis and a little R and has opal installed. Use only what a user has: the site's articles, `?help`, error messages and printed output. **Do not read opal's source, its specifications or the article's draft for this part.** Code: fork `N-DucharmeBarth/opal`; in a local throwaway branch merge `dev` of upstream (09672bb7) with `301-import`, `tmp-mcmc-check-standards` and `tmp-profile-plot-components` (small conflicts are possible in `dev/CONFIG-SPEC.md`); install it.

Do, on the new engine (`opal_setup(cfg, engine = "event_walk")`):
1. bring the bundled Opakapaka data into a model, and make a small one of your own from plain tables;
2. fit, check, look at the estimates; find out what is estimated, in which unit, and how to fix or free something;
3. make two mistakes that a beginner makes at each step: does the message help?
4. change growth, steepness, a weight, a selectivity form; fit again; compare;
5. profile B0 and one more parameter; plot by component and by fleet;
6. a grid of steepness; several starts;
7. recruitment deviations as random effects; then MCMC with a short run; what does the check say, and what would you do next?
8. biomass and depletion with uncertainty, as a table and as a figure for a report;
9. save, close R, read, go on.

Keep a log: for each step what you tried first, what you expected, what happened, how long it took you to find the way. Then, and only then, look at the code where you suggest a change.

**Findings:** ranked by how much they cost a user, each with the call, what was awkward, and a fix that is as small as possible: a better default, a name, a message, a helper that saves three lines, an argument in another place, something missing in the help. Say for each: fix before the pre-release 0.2.9003 (small, safe), later (which issue), or leave. Names and defaults that the project lead has decided are in `../../STATUS.md` (search for DECISION); question them only with a strong reason. At most 15 findings; what works well, in five lines, so that it is not changed.

## Part (b), when the orchestrator says that the article is ready

Read it once from top to bottom as that user, without stopping; write down where you lost the thread, and what you would have asked. Then run every chunk. Then:
* order and flow: does each section answer the question that the one before it raises? what can go? where is a sentence missing?
* plain words, one idea in a paragraph, terms explained where they first appear; figures that can be read without the text; numbers in the text that the article shows;
* statistical performance before stock status; no claim without evidence; limits said plainly;
* does it make you want to try opal, and do you know what to do next?
* the note at the top of the other articles.
Suggest wording where you can, as before and after. And: which awkward steps of part (a) does the article hide or work around?

**Reports:** `usability.md` and `review.md` in this folder on your own branch `claude/opal-article-review`; to the orchestrator with `send_message`, at most 20 lines for each part. Work without starting other agents; runs of a few minutes at most. Keep the session for the check of the changes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
