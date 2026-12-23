With `tails = "truncate"` and `min_size` or `max_size`, observed fish outside the size range are **added to the end bins**, while predicted fish outside it are **dropped** and the rest rescaled (CONFIG-SPEC section 5.10: "observations are pooled either way"). The end bins then compare different things, so selectivity at the ends of the range can be biased.

The default, `"accumulate"`, treats both sides alike and is not affected. No bundled model or case study is known to use `"truncate"`. The size of the bias has not been measured. The review of #221 raised this; no decision was recorded.

## Proposal

* **Now, in the help of `prep_lf_data()`, `prep_wf_data()` and `weights()`**: a warning that `"truncate"` treats observations and predictions differently.
* **In stage 1b, with #300**, for the project lead to choose:
  * A (recommended): `"truncate"` drops the tails on both sides, and the sample size is that of the fish inside the range. The legacy preset keeps today's behaviour, with a setup message.
  * B: remove the option from the default preset.

## Acceptance

* A simulated composition with fish outside the range recovers the selectivity under both options; the bias of today's behaviour is reported.
* Legacy results unchanged.
