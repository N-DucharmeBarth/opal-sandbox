# Should opal average mature weight over the lengths of an age?

**Today** opal multiplies two means at age: maturity and weight (fecundity). Mature fish are the heavier ones of their age, so the mean of the product is higher: by up to 40% at the ages where fish mature. Stock Synthesis takes the mean of the product. It is the same question as #417 for the weight of the catch.

**What it does.** Mean of the product against product of the means, new engine:

| | Opakapaka, 1 cm bins | Opakapaka, 5 cm | Bigeye (`opal_baseline`, 2 cm) |
| --- | --- | --- | --- |
| Unfished recruitment at the same B0 | -0.7% | -0.7% | **-7.5%** |
| Spawning output, all parameters held: mean, last year | -0.1%, -0.3% | -0.1%, -0.3% | -14%, **-58%** |
| **Refitted:** B0 | +0.6% | +0.7% | **+7.8%** |
| Spawning output: mean, last year | +1.0%, +0.7% | +1.1%, +0.8% | +8.9%, +9.3% |
| Last year over unfished | 0.732, 0.732 | 0.731, 0.731 | 0.206, 0.209 |
| Objective | +0.005 | +0.006 | -0.06 |

After a refit it is almost only a change of scale of spawning output: the data fit the same, and depletion hardly moves. It matters where absolute spawning biomass is used, or where B0 or other numbers are carried over from another program (the row "held"). (Both bigeye fits fail `opal_check()` only because two selectivity widths are at their lower bound; apart from these the gradient is 2e-11.)

**Which models.** All that give maturity at length and fecundity, or the weight it defaults to, at length too. That includes the short form of the help, `maturity = c(length_50 = , length_95 = )`. Of the bundled ones Opakapaka and bigeye (`opal_baseline`, `wcpo_bet`). Not yellowfin, which gives spawning potential at age, nor albacore, which gives maturity at age.

**opal 0.2.0** does the same as today's default (`R/model.R`: `sex_ratio_a * maturity_a * fecundity_a`). Both engines take `spawning_potential` at length, so a user can have the other rule now.

**What a change would touch** (default preset only; the legacy preset and imports stay):

* **Small in the code:** where both are at length, the new engine averages their product. On the engine of 0.2.0 the adapter can write the product as `spawning_potential` at length, which that engine reads already. So no new scientific version, and no change to stored fits, the golden reference or the comparison with 0.2.1.
* **Cases to decide:** with maturity at age and weight at length (or the reverse) there is no product, and it stays as it is. The sex ratio is at age and multiplies afterwards.
* **#435:** the default fecundity is the weight at length when nothing else is given, so it fits without a change.
* **Around it:** a message of `init_from()` when fit and configuration have different rules, as for the CV of length; the identity of an object; the rows in CONFIG-SPEC and ENGINE-SPEC; expected numbers in tests of the default preset with maturity at length (about 20 test files build such models; I have not counted how many compare numbers). The bundled articles that fit with the default preset would have to be rendered again. The SS3 article loses one of its two "choices to make".

***(Proposed)* Yes, under the default preset,** for the reason of #417: one rule for what depends on length, and the same as Stock Synthesis. Best before the default engine changes, so that users see one change of results, not two.

Script and output: `study/`. Nothing in opal was changed.
