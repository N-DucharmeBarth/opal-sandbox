Not posted: dropped by the user on 2026-12-29, because the effect is small (`flip/README.md`).

# opal_bias_adjust(max_refits = ): the bias adjustment can go back and forth and never settle

With `max_refits` above 1, `opal_bias_adjust()` refits until the bias adjustment `b` no longer changes. For a recruitment deviation that the data say little about, this can go on for ever: refitted with one value it asks for another, and refitted with that one it asks for the first again.

**Example.** The WCPO bigeye model in the package, with `sigma_r` fixed at 0.787. From the second refit on, the largest change is always the one of the deviation of step 202:

| Refit | `b` used | `b` it asks for |
| --- | --- | --- |
| 2 | 0 | 0.113 |
| 3 | 0.113 | 0 |
| 4 | 0 | 0.113 |
| 5 | 0.113 | 0 |

It is the same up to refit 8, the last one I ran. There is a value in between at which `b` agrees with itself, about 0.055. With `sigma_r` at 0.6, the value in the package, the same model settles in 5 to 6 refits (largest change 0.0004, then 0.0002).

**What it means for users.** The function says correctly that `b` has not settled, so no result is silently wrong. But more refits do not help, they cost 2 to 5 minutes each on this model, and which of the two values is returned depends on whether `max_refits` is even or odd. It concerns one deviation of 268 here.

**Proposal.** Do as `opal_tune_sigma_r()` does (#377): when the largest change does not shrink from one refit to the next, go only half of the way to the new `b` in the next refit. The test for "settled" stays as it is: the `b` that a refit used against the `b` it asks for. For this model that function settled at 0.055 and 0.053 for this deviation (`sigma_r` 0.786 and 0.785). Models that settle today would take the same path as before.

The numbers come from the steps of `opal_bias_adjust()` run one by one, to see the change after each refit (opal `dev` 2085bf64 plus the branch of #377, which does not change these steps).
