# Dirichlet-multinomial: rounding to integer counts distorts small composition samples

**Type:** warning in 0.2.4 or stage 1a (no change of results); for the likelihood itself it is decided (2026-12-22): from stage 1b the default preset does not round, the legacy preset does (ENGINE-SPEC R56, #300).

## Problem

The Dirichlet-multinomial is the default composition likelihood of `opal_config()`'s default preset (CONFIG-SPEC section 5.10, #246). It is fitted to integer counts that `.opal_integerize_composition()` makes from proportions x n by largest remainders. When n is small against the number of length classes that hold fish, the tails round to 0 and the fitted distribution is too narrow. Samples whose n rounds to 0 are left out.

In a test with 40 bins, multinomial data, theta 1000 and a true SD of 4.00, the mean estimate was 1.6 at n = 5, 3.5 at 20, 3.8 at 50 and 4.0 at 200. The multinomial, which is not rounded, gave 4.0 throughout.

## Which data are affected

"SD ratio" is the SD of a sample's length (or weight) distribution after rounding, divided by the SD before; the median over samples. Below 1 the data have been narrowed. "Input n" is what the default preset would use (`var_adjust` 1, no cap).

| Data | Samples | Median n | n rounds to 0 | n below 20 | SD ratio | Fish in emptied bins (median) |
|---|---|---|---|---|---|---|
| `io_yft_obs` | 1,241 | 5 | 0% | 97% | **0.89** | 26% |
| EPO bigeye, input n | 1,159 | 12.5 | 0% | 76% | **0.84** | 12% |
| NP swordfish, input n | 106 | 118 | 0% | 26% | **0.90** | 2.9% |
| NP blue shark, input n | 216 | 154 | 0% | 11% | 0.97 | 0.4% |
| SP albacore, input n | 346 | 1,070 | 0% | 0% | 1.00 | 0.1% |
| `opaka_lf` | 82 | 88.5 | 0% | 0% | 1.00 | 0.2% |
| `wcpo_bet_lf` | 568 | 304 | 0.2% | 10% | 1.00 | 0.0% |
| `wcpo_bet_wf` | 1,392 | 4,010 | 0% | 0.3% | 1.00 | 0.1% |

At the reduced sample sizes the case studies use with the multinomial, it would be worse: SD ratio 0.52 (EPO bigeye), 0.47 (blue shark, with 56% of the samples left out) and 0.72 (albacore). So a user who carries `var_adjust` over from another platform and takes the default likelihood is the worst case.

None of the bundled models and none of these stored fits uses the Dirichlet-multinomial. The table is about the data; no model was refitted.

## Options for 0.2.4 or stage 1a

| Option | Changes results? | Risk |
|---|---|---|
| **A. Say what rounding does (recommended).** `opal_setup()` issues one message per component when the Dirichlet-multinomial is used and, for some fleet, the median sample loses more than 5% of its fish to emptied bins, or any sample is left out. It names the fleets, the median n and the share left out, and the three ways out: give the number of fish measured as n and leave `var_adjust` at 1 (theta then sets the weight); pool bins; or `weights(distribution = "multinomial")` | no | low: one message in setup, computed from data it already holds |
| B. A warning on n against the number of bins only | no | low, but it misfires: the bins of a sample that hold no fish do not matter. NP swordfish (median n 118, 51 bins) is narrowed, `wcpo_bet_lf` (10% below 20) is not |
| C. The default preset takes the multinomial for fleets with small n | yes | the likelihood would depend on the data; reopens #246 |
| D. Fit unrounded data now | yes | decided for stage 1b (#300); residuals and simulation use whole counts |

The 5% limit of A is a proposal. It flags `io_yft_obs` and EPO bigeye as a whole. NP swordfish (2.9%) needs the check by fleet, which has not been run.

Today the user sees only `prep_lf_data()`'s message that counts the samples left out ("Dirichlet-multinomial integerization skipped ..."). It says nothing about the narrowing.

## Decisions for the project lead

1. Option A, and in which release: 0.2.4, stage 1a, or both?
2. Does `io_yft_obs`, whose n are already small, get a line in the documentation that uses it with the default preset?

Script: `orchestration/opal-stage-1b/prs/300-dm-rounding/sample-sizes.R`; the simulation is `prs/296-engine-spec/statistics/`.
