# A data list without `len_mid` can use a variable of that name from the workspace, without a warning

(Posted as #409.)

**What happens.** `opal_obj()` and `opal_build()` refuse or fill a data list that lacks parts of the length grid (#357). One case is left: only `len_mid` is missing and cannot be worked out, because `n_len` is not a number (text, a factor) or does not agree with the edges. The list is then left as it is, on purpose, since weight and selectivity at age need no length grid. If the model does use lengths and there is a variable `len_mid` in the workspace, the model reads that one, without a message, and the result is wrong. 0.2.4 warns in this case (`opal_data_length_grid_workspace`); `dev` does not.

**Example** (`dev` with 0.2.4 merged):

```r
i <- opaka_quickstart_inputs()
d <- i$data
len_mid <- d$len_mid + 3
d$len_mid <- NULL
d$n_len <- as.character(d$n_len)
opal_build(opal_obj(d, i$parameters, i$map))$build$objective
# 67666.7322; with the list's own grid 67665.4722
```

Without the variable the model stops with "object 'len_mid' not found".

**What to do.** Refuse the list with the error `opal_data_length_grid` when `len_mid` is missing, cannot be filled, and the model uses it. Failing that, at least when a variable of that name would be found. A list whose model needs no lengths must still build.

**Done when** the example stops with that error, a model with weight and selectivity at age still builds without `len_mid`, and both are tested.

Found in the review of the merge of 0.2.4 into `dev`. Rare: it needs a damaged `n_len` and a variable of that name.
