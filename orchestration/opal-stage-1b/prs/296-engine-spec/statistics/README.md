# Output of `composition-forms.R`

Only the theta 1000 rows measure bias: the data are multinomial, so a small fixed theta is the wrong model for them.

```
Mean estimated SD over 200 samples of 1000 fish; truth 4.00
a 1e-08 theta 20 n_eff 5 mult_pred_only 4.01 mult_both 4.01 dm_rounded 1.58 dm_unrounded 5.27 
a 1e-08 theta 20 n_eff 20 mult_pred_only 4.00 mult_both 4.00 dm_rounded 3.62 dm_unrounded 5.33 
a 1e-08 theta 20 n_eff 50 mult_pred_only 3.99 mult_both 3.99 dm_rounded 4.22 dm_unrounded 5.39 
a 1e-08 theta 20 n_eff 200 mult_pred_only 4.00 mult_both 4.00 dm_rounded 4.94 dm_unrounded 5.48 
a 1e-08 theta 20 n_eff 1000 mult_pred_only 4.01 mult_both 4.01 dm_rounded 5.41 dm_unrounded 5.42 
a 1e-08 theta 1000 n_eff 5 mult_pred_only 4.01 mult_both 4.01 dm_rounded 1.58 dm_unrounded 4.14 
a 1e-08 theta 1000 n_eff 20 mult_pred_only 4.00 mult_both 4.00 dm_rounded 3.50 dm_unrounded 4.15 
a 1e-08 theta 1000 n_eff 50 mult_pred_only 4.00 mult_both 4.00 dm_rounded 3.84 dm_unrounded 4.11 
a 1e-08 theta 1000 n_eff 200 mult_pred_only 4.00 mult_both 4.00 dm_rounded 4.03 dm_unrounded 4.09 
a 1e-08 theta 1000 n_eff 1000 mult_pred_only 4.00 mult_both 4.00 dm_rounded 4.04 dm_unrounded 4.04 
a 0.001 theta 20 n_eff 5 mult_pred_only 3.89 mult_both 4.02 dm_rounded 1.55 dm_unrounded 6.81 
a 0.001 theta 20 n_eff 20 mult_pred_only 3.86 mult_both 3.99 dm_rounded 3.63 dm_unrounded 7.21 
a 0.001 theta 20 n_eff 50 mult_pred_only 3.87 mult_both 4.01 dm_rounded 4.32 dm_unrounded 7.64 
a 0.001 theta 20 n_eff 200 mult_pred_only 3.88 mult_both 4.01 dm_rounded 5.26 dm_unrounded 8.40 
a 0.001 theta 20 n_eff 1000 mult_pred_only 3.86 mult_both 3.99 dm_rounded 8.99 dm_unrounded 8.98 
a 0.001 theta 1000 n_eff 5 mult_pred_only 3.88 mult_both 4.01 dm_rounded 1.59 dm_unrounded 4.09 
a 0.001 theta 1000 n_eff 20 mult_pred_only 3.87 mult_both 4.00 dm_rounded 3.53 dm_unrounded 4.08 
a 0.001 theta 1000 n_eff 50 mult_pred_only 3.87 mult_both 4.00 dm_rounded 3.87 dm_unrounded 4.08 
a 0.001 theta 1000 n_eff 200 mult_pred_only 3.87 mult_both 4.01 dm_rounded 4.07 dm_unrounded 4.08 
a 0.001 theta 1000 n_eff 1000 mult_pred_only 3.86 mult_both 3.99 dm_rounded 4.06 dm_unrounded 4.05 
opal_baseline lf_n : share of samples rounding to 0: 0.66 
opal_baseline wf_n : share of samples rounding to 0: 0.566 
io_yft lf_n: median 5.25 share to 0: 0 
io_yft par_sel shared levels 6 elements per level 3,3,3,3,4,4 
```
