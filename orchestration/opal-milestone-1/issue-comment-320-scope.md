Scope note (2026-12-18), from the milestone 1 handover review, part 1:

* **Seasons within a step are out of scope for stage 1a and this issue.** opal 0.2.0's `n_season > 1` (annual ages with catch by season) cannot be configured, and `opal_from_legacy()` refuses such fits. The fits that use it (npo-swo phase D, swpo-alb O1/O2) are listed as gaps under invariant 12, with the stage that adds them, not replicated. Where useful, an annual variant is fitted and its difference reported (the review's annual albacore M3 moved `B0` by +29% against the seasonal fit).
* Two small issues come first, because replication meets them daily: setup and start messages (non-finite start, several composition samples per step, wrong setup messages, `years =` for step-indexed rows), and fit outputs by name and in table units.
* Replication starts with io-yft (the reference) and npo-swo (the review's from-scratch build is a head start); epo-bet, swpo-alb and the simulation studies follow.
