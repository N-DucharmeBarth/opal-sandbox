# Gemini review of #409 (bc6ecfb2): what was done

Nothing blocking. All six findings right; fixed on `tmp-409-gemini` (64881ed3).

* 2 and 3 were **new in the branch**: a model that built before was refused (weight or selectivity at age given among the parameters; `sel_basis_f` under a longer name, which the model reads by partial matching).
* 1, 4: `opal_profile()` and an unbuilt stored object now stop at once.
* 5, 6: wording. Not done: edges of length 0 with no `n_len` (no model has them; it still stops later).
* Design question 2 (cut the workspace off): in `issue-draft-01`.
