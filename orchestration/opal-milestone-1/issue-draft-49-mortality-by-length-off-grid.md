# Natural mortality given by length is 0, without a message, for ages off the length grid

**What happens.** Natural mortality can be given by length class (a vector as long as the length grid). opal turns it into mortality at age with the age-length key. The key divides by the share of an age class that lies on the grid, plus 1e-12. For an age class that is far shorter than the first length bin that share is about 0, so the key and the mortality become 0. Nothing is said, and the result looks normal. All versions up to 0.2.4 and `dev` do this.

**Example.** Length bins from 60 cm, a mortality of 0.2 in every bin, ages with mean lengths of 5.5, 32.1, 50, 62, 70 and 75.4 cm and a CV of 0.1:

```r
library(opal)
lower <- seq(60, 140, 10)
mean_length <- c(5.5, 32.1, 50, 62, 70, 75.4)
pla <- get_pla(lower, lower + 10, mean_length, 0.1 * mean_length)
round(drop(crossprod(pla, rep(0.2, 9))), 3)
# 0.0 0.0 0.2 0.2 0.2 0.2
```

The first two age classes should have 0.2 as well.

**Who is affected.** Models with mortality by length whose first length bin starts well above the length of the youngest fish. Mortality by age, the usual case, is not affected, and none of the models in the package uses mortality by length. Maturity, fecundity and weight by length go through the same key; there a 0 for the smallest fish does little harm.

**What to do.** The new engine (#299) stops in `opal_setup()` and names the ages, their mean length and the grid; models imported from 0.2.0 get a warning and keep their result. For the engine of today: a warning in `opal_obj()` and `opal_build()` when the share on the grid is below 1e-9 and mortality is by length. Until then: start the length grid lower, or give mortality by age.

**Done when** the example, as a model, gives a message on `dev`, and a grid that covers all ages gives none.

Found in the second Gemini review of #299 and the check of its findings.
