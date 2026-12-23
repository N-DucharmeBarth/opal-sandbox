# Engine review: experiment logs (2026-12-18)

Cleaned console output of the scripts in `engine-review/scripts/` (set-up messages and blank lines removed). Timings marked in `engine-review.md` as contended were taken while other jobs of this review ran on the same 4 cores.

## v1

    par_sel dim: 17 6  n estimated: 34 
    sel_type_f: 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 
    removal_switch_f: 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 
    lf_n_f: 7 52 47 151 81 14 169 71 18 116 100 135 135 1 17 127  lf_fishery_f: 1 2 3 4 5 6 7 8 9 10 11 12 13 14 16 17 
    List of 9
     $ log_B0    :List of 4
      ..$ type : chr "normal"
      ..$ par1 : num 16.5
      ..$ par2 : num 1
      ..$ index: int 1
     $ log_cpue_q:List of 4
      ..$ type : chr "normal"
      ..$ par1 : num 10.7
      ..$ par2 : num 1.5
      ..$ index: int 4
     $ log_lf_tau:List of 5
      ..$ type  : chr "normal"
      ..$ par1  : num [1:17] 0 0 0 0 0 0 0 0 0 0 ...
      ..$ par2  : num 2
      ..$ index : int 8
      ..$ lambda: num [1:17] 1 1 1 1 1 1 1 1 1 1 ...
     $ par_sel   :List of 4
      ..$ type : chr "normal"
      ..$ par1 : num [1:17, 1:6] -0.735 -0.885 -0.897 -0.959 -0.153 ...
      ..$ par2 : num 2
      ..$ index: int 10
     $ log_L1    :List of 4
      ..$ type : chr "normal"
      ..$ par1 : num 3.09
      ..$ par2 : num 0.1
      ..$ index: int 11
     $ log_L2    :List of 4
      ..$ type : chr "normal"
      ..$ par1 : num 4.97
      ..$ par2 : num 0.2
      ..$ index: int 12
      [list output truncated]
    ================  fixed 
    max rhat 1.47591  n>1.01: 6  min/median ess_bulk 6.046127 1873.545  min tail 16.12078  n bulk<400: 5 
    div: 23 31 103  steps: 0.05520034 0.06342423 0.06219187  leap: 63.9 62.223 59.828 
    warmup div: 15 24 24  total grads: 116296 109385 111211 
    accept: 0.8486242 0.8104625 0.8043447 
      k fishery slot sel_type     mle lower upper    mean     sd  rhat ess_bulk
      1       1    1        1 -0.8356    -7     7 -0.8406 0.0657 1.001  1714.04
      2       2    1        1 -0.9219    -7     7 -0.9220 0.0230 0.999  3041.46
      3       3    1        1 -0.9120    -7     7 -0.9148 0.0232 1.001  2046.59
      4       4    1        1 -0.9144    -7     7 -0.9156 0.0310 1.004  1733.96
      5       5    1        1 -0.3616    -7     7 -0.2867 0.3414 1.021   236.71
      6       6    1        1 -1.0570    -7     7 -1.0661 0.0848 1.000  1823.11
      7       7    1        1 -0.8411    -7     7 -0.8438 0.0326 1.002  1915.87
      8       8    1        1 -0.9807    -7     7 -0.9938 0.0253 1.004  1401.73
      9       9    1        1 -1.0452    -7     7 -1.0435 0.0470 1.001  1844.75
     10      10    1        1 -1.1687    -7     7 -1.1753 0.0218 1.001  2193.80
     11      11    1        1 -0.9533    -7     7 -0.9498 0.0205 1.008   594.12
     12      12    1        1 -1.0079    -7     7 -1.0095 0.0201 1.001  2023.38
     13      13    1        1 -0.9182    -7     7 -0.9199 0.0201 1.000  2036.79
     14      14    1        1 -1.1086    -7     7 -1.9909 2.2478 1.476     6.05
     15      15    1        1 -1.0253    -7     7 -2.0374 1.1971 1.025    86.76
     16      16    1        1 -1.0338    -7     7 -1.0371 0.0499 1.001  2421.53
     17      17    1        1 -0.0607    -7     7  0.0355 0.1708 1.004   725.11
     18       1    2        1 -2.9871    -7     7 -3.5261 1.3858 1.002  1600.78
     19       2    2        1 -3.4610    -7     7 -4.1718 1.2088 1.001   759.17
     20       3    2        1 -3.4909    -7     7 -4.2523 1.1594 1.001   869.52
     21       4    2        1 -1.7553    -7     7 -1.8962 0.5190 1.006   550.54
     22       5    2        1 -0.2298    -7     7 -0.2490 0.3676 1.020   215.82
     23       6    2        1 -2.6305    -7     7 -3.2617 1.3528 1.002  1431.77
     24       7    2        1 -1.9768    -7     7 -2.3765 0.7879 1.004   590.21
     25       8    2        1 -2.7784    -7     7 -3.5022 1.0992 1.004  1159.57
     26       9    2        1 -2.7474    -7     7 -3.4709 1.2531 1.002  1215.36
     27      10    2        1 -3.5907    -7     7 -4.4905 1.0622 1.004   908.76
     28      11    2        1 -3.0571    -7     7 -3.4358 0.9456 1.004   615.12
     29      12    2        1 -3.4964    -7     7 -4.2950 1.0568 1.002  1264.88
     30      13    2        1 -3.4920    -7     7 -4.4077 1.2154 1.002   766.95
     31      14    2        1 -2.6875    -7     7 -1.9572 2.4335 1.190    11.09
     32      15    2        1 -1.9364    -7     7 -1.5130 2.1137 1.001   732.59
     33      16    2        1 -2.7450    -7     7 -3.4322 1.0999 1.005  1500.87
     34      17    2        1  0.0719    -7     7  0.1301 0.0909 1.003   826.28
       q01   q50   q99    c1    c2    c3
     -0.99 -0.84 -0.70 -0.84 -0.84 -0.84
     -0.97 -0.92 -0.88 -0.92 -0.92 -0.92
     -0.96 -0.92 -0.86 -0.91 -0.92 -0.91
     -0.98 -0.92 -0.84 -0.92 -0.92 -0.92
     -0.82 -0.35  0.89 -0.33 -0.25 -0.27
     -1.30 -1.06 -0.89 -1.06 -1.07 -1.06
     -0.91 -0.85 -0.75 -0.84 -0.84 -0.84
     -1.05 -0.99 -0.94 -1.00 -0.99 -0.99
     -1.14 -1.04 -0.95 -1.04 -1.05 -1.04
     -1.22 -1.17 -1.13 -1.18 -1.17 -1.17
     -1.01 -0.95 -0.89 -0.95 -0.95 -0.95
     -1.05 -1.01 -0.97 -1.01 -1.01 -1.01
     -0.96 -0.92 -0.88 -0.92 -0.92 -0.92
     -6.46 -1.71  4.54 -3.17 -2.65 -0.16
     -5.30 -1.81  0.21 -1.87 -2.17 -2.08
     -1.15 -1.03 -0.93 -1.04 -1.04 -1.04
     -0.29  0.02  0.56  0.05  0.04  0.03
     -7.53 -3.35 -1.09 -3.53 -3.51 -3.54
     -7.68 -4.02 -2.10 -4.19 -4.15 -4.18
     -7.26 -4.07 -2.20 -4.26 -4.21 -4.29
     -3.94 -1.81 -1.12 -1.92 -1.89 -1.88
     -1.31 -0.20  0.45 -0.27 -0.22 -0.25
     -7.18 -3.16 -0.66 -3.28 -3.18 -3.33
     -4.89 -2.21 -1.16 -2.34 -2.44 -2.35
     -6.59 -3.29 -1.83 -3.62 -3.39 -3.49
     -7.06 -3.26 -1.34 -3.55 -3.45 -3.41
     -7.63 -4.36 -2.72 -4.56 -4.53 -4.38
     -6.41 -3.23 -1.98 -3.36 -3.52 -3.43
     -7.15 -4.16 -2.48 -4.30 -4.31 -4.28
     -8.12 -4.24 -2.36 -4.34 -4.41 -4.47
     -6.93 -2.21  3.53 -2.60 -2.53 -0.75
     -5.99 -1.62  3.55 -1.43 -1.54 -1.57
     -6.49 -3.27 -1.54 -3.29 -3.55 -3.45
     -0.08  0.13  0.34  0.13  0.13  0.12
    par_sel[14]  div quantiles: -4.99 2.08 4.78  all: -5.56 -1.71 2.42 
    par_sel[31]  div quantiles: -4.7 1.78 3.87  all: -5.61 -2.21 2.44 
    par_sel[15]  div quantiles: -3.88 -1.49 -0.58  all: -4.25 -1.81 -0.54 
    par_sel[22]  div quantiles: -0.66 -0.1 0.4  all: -0.94 -0.2 0.28 
    par_sel[5]  div quantiles: -0.65 -0.25 0.76  all: -0.72 -0.35 0.34 
    Qall mean/sd:
                B0  depl_term
    [1,] 2289533.9 0.25553314
    [2,]  133641.9 0.02748869
    Q mean/sd:
              B0    R0 sigma_r depl_term  rdev_1 rdev_64 rdev_128 rdev_192 <NA>
    [1,] 2288000 22440     0.6   0.25530 -0.1123 -0.3089  -0.4227   0.4355  NaN
    [2,]  137200  1346     0.0   0.02679  0.6192  0.4754   0.4176   0.2997   NA
         rdev_mean   msy  b_msy    u_msy r_msy term_b_bmsy
    [1,]  0.006343 91280 667300 0.110300 19490     0.87530
    [2,]  0.036110  5632  39810 0.002463  1167     0.09171
    ================  random 
    max rhat 1.092176  n>1.01: 5  min/median ess_bulk 31.49223 2980.049  min tail 50.68525  n bulk<400: 5 
    div: 24 17 30 9  steps: 0.04698089 0.05749431 0.07051395 0.05956305  leap: 126.719 63.947 62.607 62.867 
    warmup div: 12 22 22 19  total grads: 186139 114689 107034 105454 
    accept: 0.8238566 0.8347844 0.7644434 0.8197007 
      k fishery slot sel_type     mle lower upper    mean     sd rhat ess_bulk
      1       1    1        1 -0.8356    -7     7 -0.8426 0.0670 1.00   2433.6
      2       2    1        1 -0.9219    -7     7 -0.9231 0.0238 1.00   3509.5
      3       3    1        1 -0.9120    -7     7 -0.9152 0.0224 1.00   3533.5
      4       4    1        1 -0.9144    -7     7 -0.9165 0.0301 1.00   2707.4
      5       5    1        1 -0.3616    -7     7 -0.3498 0.3699 1.02    145.5
      6       6    1        1 -1.0570    -7     7 -1.0628 0.0868 1.00   3309.7
      7       7    1        1 -0.8411    -7     7 -0.8462 0.0325 1.00   3093.8
      8       8    1        1 -0.9807    -7     7 -0.9951 0.0257 1.00   2191.1
      9       9    1        1 -1.0452    -7     7 -1.0487 0.0466 1.00   3039.2
     10      10    1        1 -1.1687    -7     7 -1.1760 0.0209 1.00   3162.9
     11      11    1        1 -0.9533    -7     7 -0.9507 0.0200 1.00   1035.4
     12      12    1        1 -1.0079    -7     7 -1.0109 0.0205 1.00   2941.7
     13      13    1        1 -0.9182    -7     7 -0.9205 0.0197 1.00   2117.9
     14      14    1        1 -1.1086    -7     7 -2.4836 1.2709 1.03     52.3
     15      15    1        1 -1.0253    -7     7 -2.2925 1.6371 1.09     31.5
     16      16    1        1 -1.0338    -7     7 -1.0367 0.0482 1.00   2936.7
     17      17    1        1 -0.0607    -7     7 -0.1020 0.1509 1.00   1100.4
     18       1    2        1 -2.9871    -7     7 -3.4526 1.3589 1.00   3062.6
     19       2    2        1 -3.4610    -7     7 -4.1109 1.1824 1.00   1571.9
     20       3    2        1 -3.4909    -7     7 -4.2492 1.1556 1.00   1499.3
     21       4    2        1 -1.7553    -7     7 -1.9403 0.6590 1.03    186.0
     22       5    2        1 -0.2298    -7     7 -0.3853 0.5653 1.02    124.6
     23       6    2        1 -2.6305    -7     7 -3.2979 1.4403 1.00   2280.2
     24       7    2        1 -1.9768    -7     7 -2.4169 0.8301 1.01   1087.2
     25       8    2        1 -2.7784    -7     7 -3.5533 1.1325 1.00   1657.5
     26       9    2        1 -2.7474    -7     7 -3.5111 1.2028 1.00   2487.1
     27      10    2        1 -3.5907    -7     7 -4.5524 1.0715 1.00   1171.1
     28      11    2        1 -3.0571    -7     7 -3.3491 0.8439 1.00   1424.0
     29      12    2        1 -3.4964    -7     7 -4.3374 1.1238 1.00   1486.4
     30      13    2        1 -3.4920    -7     7 -4.3174 1.1059 1.00   1348.8
     31      14    2        1 -2.6875    -7     7 -2.5308 2.0116 1.00   2126.4
     32      15    2        1 -1.9364    -7     7 -1.4024 2.1394 1.00    542.6
     33      16    2        1 -2.7450    -7     7 -3.5181 1.2071 1.00   1892.9
     34      17    2        1  0.0719    -7     7  0.0684 0.0971 1.01   1201.1
       q01   q50   q99    c1    c2    c3    c4
     -1.01 -0.84 -0.70 -0.84 -0.84 -0.84 -0.84
     -0.98 -0.92 -0.88 -0.92 -0.92 -0.93 -0.92
     -0.96 -0.91 -0.87 -0.91 -0.92 -0.91 -0.92
     -0.98 -0.92 -0.84 -0.92 -0.91 -0.92 -0.92
     -0.89 -0.41  0.82 -0.31 -0.39 -0.31 -0.39
     -1.31 -1.06 -0.88 -1.06 -1.06 -1.07 -1.06
     -0.92 -0.85 -0.76 -0.85 -0.85 -0.85 -0.85
     -1.05 -0.99 -0.94 -1.00 -0.99 -1.00 -0.99
     -1.14 -1.05 -0.95 -1.05 -1.05 -1.05 -1.05
     -1.22 -1.17 -1.14 -1.18 -1.18 -1.18 -1.18
     -1.00 -0.95 -0.90 -0.95 -0.95 -0.95 -0.95
     -1.05 -1.01 -0.97 -1.01 -1.01 -1.01 -1.01
     -0.96 -0.92 -0.88 -0.92 -0.92 -0.92 -0.92
     -5.61 -2.28 -0.77 -2.32 -2.62 -2.58 -2.41
     -6.45 -2.02  1.63 -2.19 -1.99 -2.14 -2.84
     -1.14 -1.03 -0.93 -1.04 -1.03 -1.04 -1.04
     -0.39 -0.12  0.37 -0.10 -0.11 -0.11 -0.09
     -7.16 -3.29 -1.08 -3.50 -3.46 -3.39 -3.47
     -7.47 -3.95 -2.09 -4.05 -4.08 -4.20 -4.11
     -7.66 -4.09 -2.25 -4.24 -4.29 -4.24 -4.24
     -5.16 -1.82 -1.16 -1.89 -1.81 -1.87 -2.20
     -2.53 -0.28  0.44 -0.31 -0.52 -0.30 -0.41
     -7.24 -3.13 -0.66 -3.28 -3.33 -3.26 -3.32
     -5.23 -2.26 -1.18 -2.40 -2.38 -2.47 -2.43
     -6.83 -3.32 -1.82 -3.59 -3.55 -3.56 -3.51
     -6.82 -3.38 -1.35 -3.58 -3.52 -3.52 -3.43
     -7.50 -4.38 -2.77 -4.51 -4.68 -4.56 -4.45
     -6.03 -3.19 -2.03 -3.33 -3.29 -3.42 -3.35
     -7.54 -4.17 -2.49 -4.31 -4.36 -4.36 -4.32
     -7.36 -4.16 -2.33 -4.33 -4.26 -4.37 -4.31
     -7.26 -2.55  2.11 -2.51 -2.55 -2.50 -2.56
     -6.32 -1.50  3.51 -1.40 -1.14 -1.51 -1.56
     -7.14 -3.35 -1.49 -3.51 -3.57 -3.44 -3.56
     -0.17  0.07  0.30  0.07  0.06  0.06  0.07
    par_sel[15]  div quantiles: -5.16 -2.08 0.28  all: -5.2 -2.02 -0.05 
    par_sel[14]  div quantiles: -4.52 -2.35 -0.94  all: -4.73 -2.28 -0.97 
    par_sel[22]  div quantiles: -1.22 -0.2 0.31  all: -1.52 -0.28 0.27 
    par_sel[5]  div quantiles: -0.78 -0.34 0.49  all: -0.82 -0.41 0.3 
    par_sel[21]  div quantiles: -2.54 -1.79 -1.36  all: -2.9 -1.82 -1.32 
    log_sigma_r mean sd -0.7612736 0.08362399  exp mean median sd 0.4687078 0.4661523 0.03929997 
    Qall mean/sd:
                B0  depl_term
    [1,] 2248617.8 0.26094595
    [2,]  108086.1 0.02574371
    Q mean/sd:
              B0    R0 sigma_r depl_term   rdev_1 rdev_64 rdev_128 rdev_192
    [1,] 2238000 21950 0.46680   0.26180 -0.03644 -0.2144  -0.2393   0.3303
    [2,]  112400  1103 0.04193   0.02637  0.42520  0.3627   0.3367   0.2643
         rdev_256 rdev_mean   msy  b_msy   u_msy   r_msy term_b_bmsy
    [1,] -0.03718  0.008718 89110 653200 0.10940 19060.0     0.89690
    [2,]  0.46260  0.027410  4565  32780 0.00147   957.3     0.09057
              B0    R0 sigma_r depl_term dyn_depl_term SB_term   rdev_1 rdev_64
    [1,] 2460000 24130   0.600    0.2286        0.1662  562400 -0.07389 -0.2748
    [2,] 2261000 22180   0.456    0.2437        0.1669  550800 -0.04754 -0.2149
         rdev_128 rdev_192 rdev_256 rdev_mean rdev_sd
    [1,]  -0.3904   0.3702        0   0.01008  0.3648
    [2,]  -0.2637   0.3318        0   0.03025  0.3091
           msy  b_msy  u_msy r_msy term_b_bmsy
    [1,] 99280 713200 0.1113 20930      0.7885
    [2,] 91260 655400 0.1113 19230      0.8404

## t1

    n_len 39  n_age 31  n_year 256  n_season 1  n_fishery 17  n_lf 1241  lf_switch 3 
    schemes: TRUE 39x39 14x39  nbins: 14 127 39 1114 
    lf obs cells: 45224  zero cells: 39518  frac zero: 0.8738281 
    rebin nnz frac: 0.02629849 0.07142857 
    catch obs > 0 cells: 3642 of 4352 
    --- full
    build s: 25.496  rss before/after MB: 491.918 559.7852  hwm: 745.0391 
    [2] "  InvOp      1      10.6686           NA            1"
    [3] "  InvOp      2      3.21961           NA            2"
    lines: 1021465 
    op
        NA      0      1     10    100   1000  10000 100000 100001 100002 100003 
     48383      1      1      1      1      1      1      1      1      1      1 
    100004 100005 100006 100007 100008 100009  10001 100010 100011 100012 100013 
         1      1      1      1      1      1      1      1      1      1      1 
    100014 100015 100016 
         1      1      1 
    fn ms 9  gr ms 25.5 
    --- joint Hessian
    he first s 11.597  second s 9.438  hwm 872.9453 
          lag      med      max
     [1,]   1 7.13e-01 9.65e-01
     [2,]   2 5.92e-01 9.38e-01
     [3,]   4 5.00e-01 8.80e-01
     [4,]   8 3.66e-01 7.34e-01
     [5,]  16 1.67e-01 4.88e-01
     [6,]  31 3.90e-02 1.63e-01
     [7,]  62 1.10e-01 2.90e-01
     [8,] 100 6.52e-02 2.72e-01
     [9,] 150 1.16e-02 1.02e-01
    [10,] 200 9.59e-04 4.14e-03
    [11,] 250 2.36e-06 9.08e-06
    frac |scaled H| > 1e-3: 0.8385315  >1e-2: 0.6672363  >1e-6: 0.9919128 
    rdev-block eigen: min 1.517504  max 4054.902  prior precision 2.777778  n within 10% of prior: 15  n > 10x prior: 28 
    band 8  logdet err: 107.2728  min eig: -341.5864 
    band 16  logdet err: 56.00811  min eig: -190.1575 
    band 31  logdet err: -22.8237  min eig: -9.256382 
    band 62  logdet err: -62.32723  min eig: -7.405642 
    band 124  logdet err: -22.68269  min eig: -3.102166 
    logdet 548.6031 
    --- no LF
    build s: 21.181  rss before/after MB: 752.2891 813.2148  hwm: 872.9453 
    lines: 553634 
    op
         0      1     10    100   1000  10000 100000 100001 100002 100003 100004 
         1      1      1      1      1      1      1      1      1      1      1 
    100005 100006 100007 100008 100009  10001 100010 100011 100012 100013 100014 
         1      1      1      1      1      1      1      1      1      1      1 
    100015 100016 100017 
         1      1      1 
    --- vectorize enable
    lines: 1392994 
    op
        NA      0      1     10    100   1000  10000 100000 100001 100002 100003 
    775924      1      1      1      1      1      1      1      1      1      1 
    100004 100005 100006 100007 100008 100009  10001 100010 100011 100012 100013 
         1      1      1      1      1      1      1      1      1      1      1 
    100014 100015 100016 
         1      1      1 
    fn 12396.87 
    fn ms 14  gr ms 35.5 

## t1b

    lines 1021465 
    [1] "  MulOp 399999    0.0133872           NA       399999    399991 37108" 
    [2] "  AddOp 686822      1.57729           NA       699999    680868 586347"
    [3] "D_lgamma 862532      129.086           NA       899999    899913 43720"
    lines 553634 
    [1] "  MulOp 399999      47.2253           NA       399999    398759 31305"
    [2] NA                                                                     
    [3] NA                                                                     
               op   full   nolf     lf
            AddOp 445895 253763 192132
            MulOp 355765 275700  80065
            SubOp  58085  10800  47285
         D_lgamma  53420      0  53420
            DivOp  51579   6355  45224
          ConstOp   4969   4920     49
                0   2689      0   2689
            NegOp   1419    178   1241
            ExpOp   1128   1112     16
            InvOp    308    308      0
     logspace_add    256    256      0
            LogOp    177    177      0
            AbsOp     32     32      0
            PowOp     32     32      0
           matmul     16      0     16
    {
        if (!inherits(x, "osa")) 
            return(RTMBdist::ddirmult(x, size, alpha, log = log))
        if (!isTRUE(log)) 
            stop("OSA requires log densities.")
        if (ncol(x@keep) != 1L) 
            stop("Dirichlet-multinomial OSA requires method = 'oneStepGeneric'.")
        order <- order(attr(x@keep, "ord"))
        x <- x[order]
        alpha <- alpha[order]
        n <- length(x)
        ans <- 0
        remaining <- size
        if (n > 1L) 
            for (i in seq_len(n - 1L)) {
                total <- remaining
                count <- x@x[i]
                a <- alpha[i]
                b <- sum(alpha[seq.int(i + 1L, n)])
                density <- lgamma(total + 1) - lgamma(count + 1) - 
                    lgamma(total - count + 1) + lgamma(count + a) + 
                    lgamma(total - count + b) - lgamma(total + a + 
                    b) + lgamma(a + b) - lgamma(a) - lgamma(b)
                ans <- ans + density * x@keep[i, 1L]
                remaining <- remaining - count
            }
        ans
    }
    {
        if (!isTRUE(getOption("opal.atomic_matmul", TRUE))) 
            return(a %*% b)
        prev <- RTMB::TapeConfig(list(matmul = "NA"))$matmul
        RTMB::TapeConfig(list(matmul = "atomic"))
        on.exit(RTMB::TapeConfig(list(matmul = prev)), add = TRUE)
        a %*% b
    }

## t2

    build s 28.881  hwm 878.043  openmp: 1 
    first fn at optimum (tapes the Hessian): 9.436 2 6.893 12429.26  hwm 1431.164 
    fn at optimum, inner start at its solution: 1.24 1 0 12429.26 
    gr at optimum right after fn: 3.361 1 0 NaN 
    spHess eval s: 7.394 7.511 6.64 
    joint gradient via env$f s: 0.0375 
    step 0.03 SE/coord: fn 37.3 5 30.242 12429.3 | gr after fn 3.129 1 0.002 NaN
       gr alone from the old inner start: 32.383 5 24.929 NaN 
       chord: 5 inner gradient steps in 0.39 s, + 1 Hessian: total 7.83 s; value 12429.31105236 vs TMB 12429.31105236 (diff -3.15e-10); final inner maxgr 1.1e-12
    step 0.30 SE/coord: fn 74.963 10 55.633 12433.8 | gr after fn 3.118 1 0 NaN
       gr alone from the old inner start: 78.533 10 57.29 NaN 
       chord: 10 inner gradient steps in 0.53 s, + 1 Hessian: total 6.11 s; value 12433.75575562 vs TMB 12433.75575561 (diff 5.44e-09); final inner maxgr 8.8e-13
    inner.control tol10 0.001 : fn 55.6 10 44.974 12433.76 
    inner.control grad.tol 1e-05 : fn 44.643 8 35.04 12433.76 
    inner.control smartsearch FALSE : fn 6.234 1 5.269 NaN 
    $maxit
    [1] 1000
    $trace
    [1] FALSE
    hwm 1431.164 

## t2b

    fn 12429.26 58.18 s; gr after fn 23.857 s; n NaN in gr: 0  max|gr| finite: 0.00868425 
    character(0)
    stored sdreport gradient.fixed max: 0.00868425 
    gr again 23.235 s; NaN: 0 
    newton: fn 12433.76 58.545 s; gr 21.068 s; NaN 0 
    BFGS : fn 12433.76 63.941 s; diff to newton 2.224988e-08  inner maxgr 1.289284e-05 
    CG : fn 12433.76 72.288 s; diff to newton -1.990494e-05  inner maxgr 8.821906e-05 
    L-BFGS-B : fn 12433.76 50.86 s; diff to newton -1.158069e-05  inner maxgr 4.744865e-05 

## t3

    ops: 1021465 773448  build s: 31.875 34.558 
    fn at mle: 12396.87 12396.87  diff -2.728484e-11 
    fn at perturbed: 12485.71 12485.71  diff -6.548362e-11 
    max abs gradient difference at perturbed: 4.797481e-09  max |gr| 3998.473 
    fn ms 12.5 8.5  gr ms 29.5 21 
    fn ms 9 6.5  gr ms 24 17.5 
    joint Hessian s (rows: current, skip-zero):
           [,1]   [,2]
    [1,] 13.065 10.625
    [2,] 10.853  9.343

## t4

                    sigma                 joint                logdet 
             6.000000e-01          1.239687e+04          5.485831e+02 
    laplace_at_joint_mode                    B0                  depl 
             1.243591e+04          2.459750e+06          2.286260e-01 
                     iter                 maxgr                   sec 
             2.000000e+00          1.667699e-10          2.693400e+01 
                    sigma                 joint                logdet 
             5.000000e-01          1.236812e+04          5.956612e+02 
    laplace_at_joint_mode                    B0                  depl 
             1.243071e+04          2.378287e+06          2.369223e-01 
                     iter                 maxgr                   sec 
             1.690000e+02          1.012799e-10          2.987000e+01 
                    sigma                 joint                logdet 
             4.560000e-01          1.235452e+04          6.214298e+02 
    laplace_at_joint_mode                    B0                  depl 
             1.242999e+04          2.361502e+06          2.390342e-01 
                     iter                 maxgr                   sec 
             1.720000e+02          1.190612e-10          3.072400e+01 
                    sigma                 joint                logdet 
             4.000000e-01          1.233622e+04          6.604055e+02 
    laplace_at_joint_mode                    B0                  depl 
             1.243117e+04          2.359920e+06          2.401053e-01 
                     iter                 maxgr                   sec 
             1.790000e+02          6.909298e-11          3.144300e+01 
                    sigma                 joint                logdet 
             3.500000e-01          1.231877e+04          7.029391e+02 
    laplace_at_joint_mode                    B0                  depl 
             1.243499e+04          2.381113e+06          2.393582e-01 
                     iter                 maxgr                   sec 
             1.740000e+02          9.871437e-11          2.866200e+01 
    Error in nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  : 
      NA/NaN gradient evaluation
    Calls: system.time -> nlminb
    In addition: Warning messages:
    1: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    2: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    3: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    4: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    5: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    6: In nlminb(p0, obj$fn, obj$gr, lower = lo, upper = up, control = list(iter.max = 2000,  :
      NA/NaN function evaluation
    Timing stopped at: 0.022 0 0.022
    Execution halted

## t5b

    gr 1 fn 1 H 2  62 s  best 12435.9143  maxgr 35.5  sigma_r 0.6000
    gr 2 fn 3 H 9  110 s  best 12430.5317  maxgr 26.7  sigma_r 0.4590
    gr 3 fn 4 H 18  167 s  best 12429.6847  maxgr 18.5  sigma_r 0.4517
    gr 4 fn 5 H 19  189 s  best 12429.2948  maxgr 3.72  sigma_r 0.4635
    gr 5 fn 6 H 20  212 s  best 12429.2664  maxgr 0.655  sigma_r 0.4568
    gr 6 fn 7 H 22  236 s  best 12429.2646  maxgr 0.255  sigma_r 0.4557
    gr 7 fn 8 H 23  254 s  best 12429.2645  maxgr 0.0109  sigma_r 0.4560
    gr 8 fn 9 H 24  271 s  best 12429.2645  maxgr 0.00198  sigma_r 0.4560
    result: relative convergence (4) 7  best 12429.26  reference 12429.2609; max |theta - ref| / SE: 0.000309401  sigma_r 0.455979 
    quiet: spHess s 4.942 4 3.728 ; TMB fn at 0.3 SE step 38.592 s; gr after it 17.793 s; fn at 0.03 SE step 18.406 s

## t6

            n  compress     build hwm_build  sp_first  hwm_hess   sp_eval       nnz 
      64.0000    1.0000   25.6070  791.0195    6.1910 1130.6484    0.5880 2017.0000 
            n  compress     build hwm_build  sp_first  hwm_hess   sp_eval       nnz 
     128.0000    1.0000   21.4080  842.5039   14.3660 1277.9180    1.2700 8129.0000 
            n  compress     build hwm_build  sp_first  hwm_hess   sp_eval       nnz 
      64.0000    0.0000   19.5660  783.0469   40.3920 6474.7461    0.2670 2017.0000 

## m1

    $trace.atomic
    $trace.optimize
    $nthreads
    $trace.parallel
    $tmbad.atomic_sparse_log_determinant
    $tmbad_deterministic_hash
    $tape.parallel
    $optimize.parallel
    $autopar
    $optimize.instantly
    $debug.getListElement
    $tmbad.sparse_hessian_compress
    n par: 304  fn: 12396.87  max gr: 1.481435e-10 
    Optimizing marginal posterior with 304 fixed effects and 0 random effects...
    Getting Qinv and stats for fixed effects...
    Qinv is 0.66% sparse | Ratio of marginal SDs=203.2 | Max abs cor >=0.9423
    log-posterior at inits=(-12396.87,-12396.87,-12396.87); at conditional mode=-12396.871
    Starting MCMC sampling...
    Preparing parallel workspace...
    Warning message:
    In .get_inputs(obj = obj, skip_optimization = skip_optimization,  :
      Some gradients were identically 0 at initial optimization values. Typically this indicates a misspecified model. Investigate model structure and retry.
    wall s: 1742.859 
    div: 8 17 14  leap: 62.572 62.474 62.254  step: 0.05816565 0.0661673 0.06433042 
           variable     rhat  ess_bulk  ess_tail
    279  par_sel[5] 1.114732  25.14207  13.85994
    294 par_sel[20] 1.086734  26.86981  21.27924
    285 par_sel[11] 1.009510 253.67433 184.65786
    180 rdev_y[162] 1.022087 286.64130 124.51229
    300 par_sel[26] 1.005142 300.31175 160.12599
    293 par_sel[19] 1.007487 340.35897 159.19069
    296 par_sel[22] 1.010060 376.23022 298.45489
    305        lp__ 1.010485 408.25149 948.84436
    299 par_sel[25] 1.007802 465.08939 264.33869
    182 rdev_y[164] 1.002752 515.33644 410.85133
    max rhat 1.114732 

## t8

    gr 1 fn 1  58 s  best 12435.914299  maxgr 35.5  sigma_r 0.6000
    gr 2 fn 3  161 s  best 12430.531736  maxgr 26.7  sigma_r 0.4590
    gr 3 fn 4  250 s  best 12429.684657  maxgr 18.5  sigma_r 0.4517
    gr 4 fn 5  305 s  best 12429.294801  maxgr 3.72  sigma_r 0.4635
    gr 5 fn 6  340 s  best 12429.266400  maxgr 0.655  sigma_r 0.4568
    gr 6 fn 7  370 s  best 12429.264597  maxgr 0.255  sigma_r 0.4557
    gr 7 fn 8  396 s  best 12429.264473  maxgr 0.0109  sigma_r 0.4560
    gr 8 fn 9  422 s  best 12429.264473  maxgr 0.00198  sigma_r 0.4560
    result: relative convergence (4) 7  best 12429.264473 reference 12429.264473  max |theta - ref| / SE: 0.000309401  total s 421.837 

## t5 (first attempt: quiet single-call timings of TMB's route)

    quiet: spHess s 3.793 3.799 4.088 ; TMB fn at 0.3 SE step 36.605 s; gr after it 15.773 s; fn at 0.03 SE step 15.225 s
