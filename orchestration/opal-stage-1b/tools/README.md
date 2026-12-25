# Check scripts

Set `OPAL_SCRATCH`, then from anywhere:

* `suite.sh <commit> <name> [<base commit>]`: extended suite and R CMD check side by side, then the ~10,000 stored setup results of both commits compared. About 80 min, 1.5 h with other work beside it.
* `touched.sh <commit> <name>`: only the touched files, the engine, specification and reference tests, and R CMD check. About 60 min. Its base commits (b5d3d735, c4926d37..d7964147) are those of 2026-12-24: change them.
* `mem.sh <commit> <name> <cases>`: the memory gate, for example with `opaka_setup`.

The first two need opal 0.2.1 in `$OPAL_SCRATCH/reflib` (`git worktree` at tag v0.2.1, `R CMD INSTALL -l`). These copies have been checked for syntax only since the paths were made general.
