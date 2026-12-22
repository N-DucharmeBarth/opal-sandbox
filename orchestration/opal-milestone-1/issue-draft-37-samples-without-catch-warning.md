# opal_setup(): warn about composition samples in steps where their fleet has no catch

Part of the 0.2.4 maintenance release. Decided 2026-12-22.

## Problem

opal predicts a composition from the fleet's catch at age in that step. Without catch that is 0, so the sample is compared with a flat composition (every bin equally likely), with no message. In `io_yft_data` this holds for 69 of 1,114 length samples: 24 of 116 for fleet 10, 29 of 135 for fleet 12 and 16 of 135 for fleet 13.

Under the multinomial these samples do not affect the estimates. Under the Dirichlet-multinomial, the default, they look like a very poor fit and so affect the fleet's estimated overdispersion.

## Proposal

* `opal_setup()` and the start of a fit from a data list warn once, with a classed condition, naming the fleets, the number of samples and the first steps by the calendar, and what to check: missing catch, or a sample in the wrong step. Length and weight compositions.
* No result changes in 0.2.x.

Stage 1b compares such samples with the numbers at age times the fleet's selectivity in that step, under the default preset (#296). Where there is catch, that is the same prediction as today.

## Acceptance

* A test for a sample without catch, one for a data set without any, and one for a fleet used only as an index.
* Objective and gradient of the bundled models unchanged.
* The message is in the CONFIG-SPEC catalogue; NEWS entry.
