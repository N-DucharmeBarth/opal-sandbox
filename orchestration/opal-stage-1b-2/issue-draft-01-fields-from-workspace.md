# A data list that lacks a field can take it from the workspace, without a message

**What happens.** `opal_model()` reads its fields by name. If the data list lacks one, R looks for a variable of that name in the user's workspace. Without such a variable the model stops ("object 'M' not found"). With one, it builds and the result is wrong, with no message. #409 closes this for `len_mid` only.

**Example** (Opakapaka, objective with the list's own values 67,665.47):

```r
i <- opaka_quickstart_inputs()
d <- i$data
M <- d$M * 1.1
d$M <- NULL
opal_build(opal_obj(d, i$parameters, i$map))$build$objective
# 67595.75
```

The same happens on Opakapaka with 16 numeric fields, among them `M`, `maturity`, `fecundity`, `lw_a`, `lw_b`, `A2`, `n_len` and `catch_obs_ysf` (each removed from the list and put into the workspace).

**Who is affected.** Only models given as a data list, `opal_obj(data, parameters, map)`, from which a field is missing. `opal_setup()` writes every field, and the new engine reads its inputs from its own tables only. So the problem ends with the 0.2.0 engine (#309).

**What to do.** `opal_obj()` checks that the fields which every model needs are in the list, and names those that are missing. Fields that only some models need (`lw_a` and `lw_b` without `weight`, for example) are checked under that condition, as #409 does for `len_mid`.

**Done when** the example stops with an error that names `M`, also with `M` in the workspace; a test removes each field of the bundled lists in turn and gets the same outcome with and without a variable of that name.

Found in the review of #409.
