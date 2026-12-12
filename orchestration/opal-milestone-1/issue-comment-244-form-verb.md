Scope addition (project lead, 2026-12-12): a `form()` verb.

The verbs in the specification (CONFIG-SPEC §6.2) can vary, mirror, weight and give priors to a quantity, but none sets its functional form (e.g. logistic instead of double-normal selectivity for one fleet, or Richards growth). Today that needs a direct edit of `versions` plus a hand replacement of the version's `parameters` rows.

* `form(cfg, quantity, target = NULL, form, basis = NULL)`: rewrites the `versions` row's `form` (and `basis`) and replaces that version's `parameters` rows with the new form's defaults (#246's rules where they exist).
* An unknown form for the quantity is an error naming the allowed forms (§7.2); for a mirrored or varied target it applies to every version of the target, with a message.
* This PR adds `form()` to CONFIG-SPEC §6.2 and its messages to §9.3, with the same acceptance as the other verbs (verb and direct table edit give identical configurations; documented rows; example).
