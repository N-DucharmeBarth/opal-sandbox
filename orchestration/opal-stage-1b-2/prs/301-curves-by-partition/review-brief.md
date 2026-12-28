# #301, curves by partition: brief for the two reviews

Frozen head: **5d734b1c** (`tmp-301-partition` on the fork; read it in `/home/user/opal-301p`), base `upstream/dev` 96d9bf53. Read `brief.md` (with "Added by the project lead" at its end), `notes.md`, `pr-draft.md` here, then `git diff 96d9bf53 5d734b1c`. Do not read the other review. Report only: change, commit and push nothing; do not check out another commit in `/home/user/opal-301p` (make your own worktree under your scratch folder).

**Both reviews**
* Is any number wrong for partitions that differ? Work it out by another route, not from the branch's own tests or helper.
* Is any result of today's models changed? Compare with the base yourself, on at least two bundled models and both presets.
* Is anything left out in silence? What the tables cannot carry must be listed (`not_run`) or refused.
* The four decisions of the project lead and the two additions: built and written down as decided?

**Usual review** (`review.md`): code against ENGINE-SPEC, DESIGN and CONTRIBUTING, with extra weight on: each existing test that was changed or removed (is anything checked less than before? the two removed checks of the refusal in particular); readability (R51); the specification texts, R59 and R60; time to make a tape and gradient time, alternating with the base, at least five pairs on `wcpo_bet` and `io_yft`; `notes.md` and `pr-draft.md` against what is true.

**Design and breaking** (`review-design-and-break.md`): does this shape carry stages 5, 7, 9, 10, 11a, 11b (DESIGN 7) without being rewritten, above all sexes x areas x morphs together, where a fishery takes from one area; try to break it: hand-made inputs with 3 to 12 partitions, overlapping, missing and out of order sets, biology or selectivity that changes over the steps for some partitions only, samples covering part of a morph or sex, weight samples with relationships whose bins do not meet, both removal methods, one-step-ahead residuals and simulation; your own mistakes on purpose, at least 20, not those in `notes.md`; the merge with B1 (643c1c17) and an object stored before it.

**Ruling asked for:** R59 and R60 with "a partition without a row is not fished", one set of weight bins for all partitions of a sample, and the rule on `partition` in public tables: right, or what instead?

Machine, R and scripts as in `brief.md`. Install into your own library, not `/opt/lib301p`. At most one R process at a time each, two for the whole suite; the other reviewer uses the machine too, so do not time while it is busy without saying so. Findings: blocking / should fix / note, each with place, input, what happens, what should happen, and whether you ran it. Write your file in this folder (not committed), then a report of at most 20 lines.
