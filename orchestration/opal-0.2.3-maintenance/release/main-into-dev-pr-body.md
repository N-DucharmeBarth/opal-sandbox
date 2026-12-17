<!-- claude-projects-attribution: {"github_login":"N-DucharmeBarth"} -->
_Requested by **Nicholas** · [project thread](https://claude.ai/code/project/chan_0121rmURzPv1fnme9m4LE8jm?thread=cmsg_0121rmURzPv1fnme9m4LE8jmLFKmUDyBzMQ9qWNT4u78io)_

Merges `main` (0.2.3, PR 335, 898a385) back into `dev`.

* Changes on `dev`: DESCRIPTION version 0.2.3, the `# opal 0.2.3` NEWS section, README version mentions. Nothing under `R/`, `tests/`, `man/` or NAMESPACE changes (`git diff upstream/dev` is empty there).
* Conflicts, all resolved to `dev`'s side because 0.2.3's release-only adaptations (hand-built `opal_data_catch_invalid` without `R/conditions.R`; tests for `main`'s `opal_baseline`, which still holds the -1; `.resolve_bundled_model()` without `fn`) do not apply to `dev`: `R/get-data.R`, `R/opal-validation.R`, `tests/testthat/test-biological-validation.R`.

Merge with a merge commit.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
