#C Atlantic bigeye tuna, rebuilt from public sources; NOT the ICCAT assessment
0 #_wtatage
1 #_N_growth_patterns
1 #_N_platoons
4 #_recr_dist_method
1 #_recr_global_area
1 #_N_settlement
0 #_unused
1 1 1 0 #_GPattern month area age
0 #_N_block_patterns
1 #_time-vary parm bound check
1 1 1 1 1 #_autogen: read all
3 #_natM_type: vector by age
0.331993 0.253238 0.207998 0.177759 0.160035 0.148867 0.139398 0.131345 0.124475 0.118155 0.11278 0.108197 0.104279 0.100546 0.097374 0.094674 0.092374 0.090077 0.088138 0.086505 0.08513 0.083663 0.082445 0.081439 0.080615 0.079646 0.078863 0.07824 0.077752 0.07709 0.076577 0.076192 0.075915 0.075446 0.075104 0.07487 0.074727 0.074226 0.073866 0.073625 0.073487 0.07412 0.074693 0.075212
2 #_GrowthModel: Richards
0 #_Age_L1
999 #_Age_L2
-999 #_exponential decay
0 #_placeholder
0 #_SD_add_to_LAA
0 #_CV_pattern
3 #_maturity: vector by age
0 0 0 0 0 0 0 0 0 0.5 0.5 0.5 0.5 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_ages 0-10
1 #_first mature age
1 #_fecundity: proportional to weight
0 #_hermaphroditism
1 #_parameter offset
10 90 31.9025 0 99 0 -3 0 0 0 0 0 0 0 # L at age 0
100 260 178.6 0 99 0 -3 0 0 0 0 0 0 0 # L-infinity
0.05 1 0.105 0 99 0 -3 0 0 0 0 0 0 0 # K
-10 10 0.00034 0 99 0 -3 0 0 0 0 0 0 0 # Richards
0.01 0.5 0.1 0 99 0 -3 0 0 0 0 0 0 0 # CV young
0.01 0.5 0.067 0 99 0 -3 0 0 0 0 0 0 0 # CV old
0 1 2.396e-05 0 99 0 -3 0 0 0 0 0 0 0 # Wtlen a
1 4 2.9774 0 99 0 -3 0 0 0 0 0 0 0 # Wtlen b
1 200 100 0 99 0 -3 0 0 0 0 0 0 0 # Mat50 (not used)
-3 3 -0.25 0 99 0 -3 0 0 0 0 0 0 0 # Mat slope (not used)
0 3 1 0 99 0 -3 0 0 0 0 0 0 0 # Eggs a
0 3 0 0 99 0 -3 0 0 0 0 0 0 0 # Eggs b
0 2 1 0 99 0 -3 0 0 0 0 0 0 0 # Cohort growth deviation
1e-06 0.999999 0.5 0 99 0 -3 0 0 0 0 0 0 0 # Fraction female
0 0 0 0 0 0 0 0 0 0 #_seasonal effects
3 #_Beverton-Holt
0 #_use steepness in initial equilibrium
0 #_not used
6 13 9.4 0 99 0 1 0 0 0 0 0 0 0 # ln R0
0.2 1 0.8 0 99 0 -3 0 0 0 0 0 0 0 # steepness
0 2 0.726 0 99 0 -3 0 0 0 0 0 0 0 # sigma R
-5 5 0 0 99 0 -4 0 0 0 0 0 0 0 # regime
0 0 0 0 99 0 -4 0 0 0 0 0 0 0 # autocorrelation
2 #_do_recdev: need not sum to zero
97 #_first main
292 #_last main
3 #_phase
1 #_advanced options
0 #_no early deviations
-4 #_early phase
0 #_forecast phase
1 #_lambda
-139 #_bias adjustment
113 #_bias adjustment
288 #_bias adjustment
344 #_bias adjustment
0.8 #_bias adjustment
0 #_period of cycles
-5 #_min recdev
5 #_max recdev
0 #_read recdevs
0.3 #_F ballpark
-1999 #_F ballpark year
1 #_F method: Pope
0.95 #_max harvest rate
#_fleet link link_info extra_se biasadj float
11 1 0 0 0 0 #_joint longline index
26 1 0 0 0 1 #_index on floating objects
-9999 0 0 0 0 0
-20 5 -8.14 0 99 0 1 101 0 0 0 0 0 0 # LnQ_LL_Japan_TRO
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # LnQ_FOB (analytic)
-2 2 -0.07 0 99 0 1 #_LnQ, effect of the 1979 step
#_size selectivity: pattern 24 double normal, 27 spline, 1 logistic, 5 like another fleet
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
1 0 0 0
1 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
5 0 0 18
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
5 0 0 4
#_age selectivity
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
25 190 58 0 99 0 2 0 0 0 0 0 0 0 # peak_F1
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F1
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F1
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F1
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F1
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F2
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F2
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F2
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F2
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F2
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F3
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F3
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F3
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F3
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F3
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F4
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F4
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F4
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F4
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F4
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F5
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F5
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F5
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F5
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F5
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F6
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F6
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F6
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F6
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F6
25 190 55.38 0 99 0 2 0 0 0 0 0 0 0 # peak_F7
-20 4 -12.16 -12.16 1.216 6 3 0 0 0 0 0 0 0 # top_F7
-1 10 3.94 3.94 0.394 6 3 0 0 0 0 0 0 0 # ascend_F7
-1 12 8.31 0 99 0 4 0 0 0 0 0 0 0 # descend_F7
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 47.7 0 99 0 2 0 0 0 0 0 0 0 # peak_F8
-20 4 -0.77 -0.77 0.077 6 3 0 0 0 0 0 0 0 # top_F8
-1 10 3.91 0 99 0 3 0 0 0 0 0 0 0 # ascend_F8
-1 12 6.76 0 99 0 4 0 0 0 0 0 0 0 # descend_F8
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 93.3 0 99 0 2 0 0 0 0 0 0 0 # peak_F9
-20 4 -12.2 -12.2 1.22 6 3 0 0 0 0 0 0 0 # top_F9
-1 10 6.42 0 99 0 3 0 0 0 0 0 0 0 # ascend_F9
-1 12 8.17 0 99 0 4 0 0 0 0 0 0 0 # descend_F9
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 117.65 0 99 0 2 0 0 0 0 0 0 0 # peak_F10
-20 4 -10.84 -10.84 1.084 6 3 0 0 0 0 0 0 0 # top_F10
-1 10 6.4 0 99 0 3 0 0 0 0 0 0 0 # ascend_F10
-1 12 6.88 0 99 0 4 0 0 0 0 0 0 0 # descend_F10
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 132.79 0 99 0 2 0 0 0 0 0 0 0 # peak_F11
-20 4 -10.45 -10.45 1.045 6 3 0 0 0 0 0 0 0 # top_F11
-1 10 6.82 0 99 0 3 0 0 0 0 0 0 0 # ascend_F11
-1 12 7.46 0 99 0 4 0 0 0 0 0 0 0 # descend_F11
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 128.18 0 99 0 2 0 0 0 0 0 0 0 # peak_F12
-20 4 -11.75 -11.75 1.175 6 3 0 0 0 0 0 0 0 # top_F12
-1 10 6.93 0 99 0 3 0 0 0 0 0 0 0 # ascend_F12
-1 12 7.27 0 99 0 4 0 0 0 0 0 0 0 # descend_F12
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 124.63 0 99 0 2 0 0 0 0 0 0 0 # peak_F13
-20 4 -1.96 -1.96 0.196 6 3 0 0 0 0 0 0 0 # top_F13
-1 10 6.76 0 99 0 3 0 0 0 0 0 0 0 # ascend_F13
-1 12 5.92 0 99 0 4 0 0 0 0 0 0 0 # descend_F13
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
60 180 120.92 0 99 0 2 0 0 0 0 0 0 0 # L50_F14
1 60 23.36 23.36 2.336 6 3 0 0 0 0 0 0 0 # width_F14
60 180 108.92 0 99 0 2 0 0 0 0 0 0 0 # L50_F15
1 60 24.03 24.03 2.403 6 3 0 0 0 0 0 0 0 # width_F15
25 190 147.65 147.65 14.765 6 2 0 0 0 0 0 0 0 # peak_F16
-20 4 -4.63 -4.63 0.463 6 3 0 0 0 0 0 0 0 # top_F16
-1 10 7.49 0 99 0 3 0 0 0 0 0 0 0 # ascend_F16
-1 12 7.62 7.62 0.762 6 4 0 0 0 0 0 0 0 # descend_F16
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 50 0 99 0 2 0 0 0 0 0 0 0 # peak_F17
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F17
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F17
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F17
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F17
25 190 113.65 0 99 0 2 0 0 0 0 0 0 0 # peak_F18
-20 4 -11.96 -11.96 1.196 6 3 0 0 0 0 0 0 0 # top_F18
-1 10 6.3 0 99 0 3 0 0 0 0 0 0 0 # ascend_F18
-1 12 7.27 0 99 0 4 0 0 0 0 0 0 0 # descend_F18
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 133.61 0 99 0 2 0 0 0 0 0 0 0 # peak_F19
-20 4 -12.89 -12.89 1.289 6 3 0 0 0 0 0 0 0 # top_F19
-1 10 6.64 0 99 0 3 0 0 0 0 0 0 0 # ascend_F19
-1 12 6.75 0 99 0 4 0 0 0 0 0 0 0 # descend_F19
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
25 190 142.2 0 99 0 2 0 0 0 0 0 0 0 # peak_F20
-20 4 -11.99 -11.99 1.199 6 3 0 0 0 0 0 0 0 # top_F20
-1 10 7.06 0 99 0 3 0 0 0 0 0 0 0 # ascend_F20
-1 12 7.54 0 99 0 4 0 0 0 0 0 0 0 # descend_F20
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
-1 60 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 60 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
25 190 138 0 99 0 2 0 0 0 0 0 0 0 # peak_F22
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F22
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F22
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F22
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F22
25 190 46 0 99 0 2 0 0 0 0 0 0 0 # peak_F23
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F23
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F23
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F23
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F23
25 190 42 0 99 0 2 0 0 0 0 0 0 0 # peak_F24
-20 4 -4 -4 2 6 3 0 0 0 0 0 0 0 # top_F24
-1 10 5 0 99 0 3 0 0 0 0 0 0 0 # ascend_F24
-1 12 6 0 99 0 4 0 0 0 0 0 0 0 # descend_F24
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-9 9 -2 -2 2 6 4 0 0 0 0 0 0 0 # end_F24
25 190 47.7 0 99 0 2 0 0 0 0 0 0 0 # peak_F25
-20 4 -0.77 -0.77 0.077 6 3 0 0 0 0 0 0 0 # top_F25
-1 10 3.91 0 99 0 3 0 0 0 0 0 0 0 # ascend_F25
-1 12 6.76 0 99 0 4 0 0 0 0 0 0 0 # descend_F25
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # start
-20 9 -15 0 99 0 -4 0 0 0 0 0 0 0 # end
-1 60 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 60 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
0 #_2D_AR1
0 #_tags
4 1 0.8803 #_Francis weight
4 2 1.0003 #_Francis weight
4 3 0.5776 #_Francis weight
4 4 4.8682 #_Francis weight
4 5 1.3079 #_Francis weight
4 6 0.6475 #_Francis weight
4 7 1 #_Francis weight
4 8 1.1967 #_Francis weight
4 9 0.9592 #_Francis weight
4 10 0.9431 #_Francis weight
4 11 1.5632 #_Francis weight
4 12 1.9322 #_Francis weight
4 13 0.4793 #_Francis weight
4 14 10.4171 #_Francis weight
4 15 1.8787 #_Francis weight
4 16 0.4253 #_Francis weight
4 17 0.4589 #_Francis weight
4 18 1.0979 #_Francis weight
4 19 3.8997 #_Francis weight
4 20 2.0745 #_Francis weight
4 22 0.3759 #_Francis weight
4 23 0.5776 #_Francis weight
4 24 0.6475 #_Francis weight
4 25 1.1967 #_Francis weight
-9999 1 0
1 #_maxlambdaphase
1 #_sd_offset
1 11 1 10 1 #_longline index
13 1 1 1000 1 #_crash penalty
-9999 1 1 1 1
0 #_extra SD reporting
999
