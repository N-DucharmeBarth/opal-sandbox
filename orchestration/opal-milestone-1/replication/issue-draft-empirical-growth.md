# Growth given as mean length and SD at age

Found in #320 (south Pacific albacore, from MULTIFAN-CL), still so on opal `dev` 59bd47ab.

`biology()` takes the parameters of a growth curve. MFCL reports mean length and SD at each age, so a curve with age-specific K multipliers has to be fitted outside opal, its multipliers written into `cfg$parameters` by hand and the SDs set with two `parameter_values()` calls.

A growth form that takes lengths and SDs at age as fixed inputs would remove all three steps. #381 covers the K multipliers only; #384 (add your own form) is how it could be written. Proposed: decide in stage 1b whether it is a built-in form.
