# Notes: the article on SS3

Branch `tmp-ss3-benchmark-article` 8fc0dd78 on `tmp-433-on-chain` 622a6870. Rendered: `opal-ss3-benchmark.html`.

* **New since the study:** opal multiplies mean maturity by mean weight at age; SS3 averages their product over the lengths of an age. A user can give the product (`spawning_potential`), and the article does. With the default inputs wide bins hide it. Whether opal should average the product by itself, as #417 does for the catch, is a question for the design.
* **Not as in the brief:** "one alone is worse than neither" holds for the sizes (4.5%) but not for the catch (2.1% below, against 2.7% above). The rest after both is 0.03% on average and 0.1% at most, not 0.2%.
* The model of the article has one minimum: eight of eight starts reach it. My warning on starts was of the example's own set-up with 5 cm bins.
* The fits differ a little from the study (1.14, 1.10 and 1.04 for 1.135, 1.093 and 1.034), because the model is built with `opal_config()` and its defaults.
* The data do not cover the whole 14%: B0 from 3,900 to 5,100 t moves spawning biomass only from 1.10 to 1.19 times SS3's. The article says so.
