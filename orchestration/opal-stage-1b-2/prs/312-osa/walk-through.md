# Walk-through: residuals on the new engine

**What it does.** A one-step-ahead residual says where an observation falls in the distribution that the model gives it, knowing the observations before it. If the model is right the residuals look like draws from a standard normal distribution: mean 0, SD 1, no pattern. `x <- opal_osa(x)` now makes them for fits of the new engine, and the two plots show them.

![Residuals of Opakapaka by year](opakapaka-residuals.png)

![SDNR by data set](opakapaka-sdnr.png)

The SDNR is the SD of the residuals of a data set. Near 1 is good; the index lies far below 1, so the model assumes a larger index error than the data show.

**How to use it.**

    x <- opal_osa(x)
    opal_derived(x, "osa")$summary      # SDNR by data set
    opal_derived(x, "osa")$residuals    # every observation, with a reason where there is no residual
    plot_osa_residuals(x)
    opal_osa(x, fleets = "fleet_1", years = 1990:2000)   # a part; the same numbers

**With random effects it is slow.** Each residual needs many optimisations of the recruitment deviations. Opakapaka takes about one to one and a half hours on one core; the quarterly models for IO yellowfin and WCPO bigeye would take weeks. opal says the expected time first and stops above 24 hours. A much faster way was tried and is waiting for your decision (`alternatives.md`).

**The first value of an averaged catchability.** When opal averages over q and nothing says what q is, the first index value cannot be a surprise: any value is as good as any other. It only tells the model the level. So it has no residual, and the table says so. The values after it are judged as usual.

**How it was checked.** By hand, against the 0.2.0 engine, and on simulated data where the model is true. Details in the draft.

**Can a residual be wrong and look right?** With random effects the calculation looks for the most likely set of recruitments, and could find the wrong one if two quite different sets explain the data about equally well. I tested this against exact integration with two and three recruitment deviations, strong outliers and weak year classes: none of about 5,800 residuals was off by more than 0.14. Starting the search elsewhere as a second check does not work: where residuals are wrong (only in artificial models), the second start gives the same wrong answer. So there is no such check, and the help says what is known.

**What could go wrong.** The expected time is an estimate and can be off by a factor of two. A run that is interrupted keeps nothing.

**Does it change results, help or NEWS?** No fit changes. Help of `opal_osa()` has a new section and an example; one NEWS entry; ENGINE-SPEC and CONFIG-SPEC have the rules and messages.

**Still *(proposed)*:** the limit of 24 hours, and that opal's own wide prior on q counts as no prior for the first value.
