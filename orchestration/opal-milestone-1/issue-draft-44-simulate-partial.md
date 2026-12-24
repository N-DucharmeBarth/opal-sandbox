# simulate() returns no compositions at all when one sample or fleet is left out

Found while making the random-effects reference (#340). The same in opal 0.2.3, on `release-0.2.4` and on `dev`, with all three composition likelihoods, and without a message.

## What happens

| What is left out | What `simulate()` does not return |
| --- | --- |
| one length sample with sample size 0 | all length compositions |
| a fleet switched off (`removal_switch_f`, or `use = FALSE` through the interface) | all length compositions, and all weight compositions if the fleet has both |

The data that are returned are not affected by this. A simulation study that writes the simulated data over the observed ones would keep the **observed** compositions for every fleet and not notice: a self-test of the model would then look better, or worse, than it is.

## Why

RTMB returns a data vector from `simulate()` only if every element of it was drawn. opal draws the samples that the model uses, so one that is left out makes the whole vector disappear.

## Proposal

* **New engine (#300, #363):** the observation vector holds only the samples that are used, so this cannot happen. A test for it: one fleet off, one sample of size 0.
* **Until then, on `dev`:** give the left-out samples their observed values when simulating, about ten lines for each of lengths and weights. If that turns out to change more than simulation, stop with an error that names the fleet instead.

## Acceptance

* With a fleet off, and with a sample of size 0, `simulate()` returns all lengths and weights; the samples in use are drawn, the others are as observed.
* Objective, gradient and residuals are unchanged for the bundled models.
* The help says that samples left out are not simulated.
