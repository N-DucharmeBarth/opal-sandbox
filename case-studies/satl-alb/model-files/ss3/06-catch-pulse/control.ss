#C South Atlantic albacore, rebuilt from public sources; NOT the ICCAT assessment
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
0 0 0 0 0 #_autogen
2 #_natM_type: Lorenzen
11 #_reference age
1 #_GrowthModel: von Bertalanffy
0 #_Age_L1
999 #_Age_L2
-999 #_exponential decay
0 #_placeholder
0 #_SD_add_to_LAA
0 #_CV_pattern
3 #_maturity: vector by age
0 0 0 0 0 0.5 1 1 1 1 1 1 1 1 1 1 #_ages 0-15
1 #_first mature age
1 #_fecundity: proportional to weight
0 #_hermaphroditism
1 #_parameter offset
0.05 1 0.36 0 99 0 -3 0 0 0 0 0 0 0 # NatM at age 11
5 60 23.1668 0 99 0 -3 0 0 0 0 0 0 0 # L at age 0
80 160 121.24 0 99 0 -3 0 0 0 0 0 0 0 # Linf
0.05 0.6 0.238 0 99 0 -3 0 0 0 0 0 0 0 # K
0.01 0.5 0.125 0 99 0 -3 0 0 0 0 0 0 0 # CV young
0.01 0.5 0.125 0 99 0 -3 0 0 0 0 0 0 0 # CV old
0 1 1.3718e-05 0 99 0 -3 0 0 0 0 0 0 0 # Wtlen a
1 4 3.0973 0 99 0 -3 0 0 0 0 0 0 0 # Wtlen b
1 100 55 0 99 0 -3 0 0 0 0 0 0 0 # Mat50 (not used)
-3 3 -0.25 0 99 0 -3 0 0 0 0 0 0 0 # Mat slope (not used)
0 3 1 0 99 0 -3 0 0 0 0 0 0 0 # Eggs a
0 3 0 0 99 0 -3 0 0 0 0 0 0 0 # Eggs b
0 2 1 0 99 0 -3 0 0 0 0 0 0 0 # Cohort growth deviation
1e-06 0.999999 0.5 0 99 0 -3 0 0 0 0 0 0 0 # Fraction female
0 0 0 0 0 0 0 0 0 0 #_seasonal effects
3 #_Beverton-Holt
0 #_use steepness in initial equilibrium
0 #_not used
5 14 10.8 0 99 0 1 0 0 0 0 0 0 0 # ln R0
0.2 1 0.75 0 99 0 -3 0 0 0 0 0 0 0 # steepness
0 2 0.4 0 99 0 -3 0 0 0 0 0 0 0 # sigma R
-5 5 0 0 99 0 -4 0 0 0 0 0 0 0 # regime
0 0 0 0 99 0 -4 0 0 0 0 0 0 0 # autocorrelation
2 #_do_recdev
1970 #_first main
2020 #_last main
2 #_phase
1 #_advanced options
1960 #_first early
3 #_early phase
0 #_forecast phase
1 #_lambda
1955 #_bias adjustment
1975 #_bias adjustment
2018 #_bias adjustment
2023 #_bias adjustment
0.45 #_bias adjustment
0 #_period of cycles
-5 #_min recdev
5 #_max recdev
0 #_read recdevs
0.2 #_F ballpark
-1999 #_F ballpark year
1 #_F method: Pope
0.95 #_max harvest rate
0 2 0.0289887 0 99 0 -1 #_initial F, fleet 2
#_fleet link link_info extra_se biasadj float
6 1 0 0 0 1
7 1 0 0 0 1
8 1 0 0 0 1
9 1 0 0 0 1
10 1 0 0 0 1
-9999 0 0 0 0 0
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # ln q (analytic)
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # ln q (analytic)
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # ln q (analytic)
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # ln q (analytic)
-25 25 -8 0 99 0 -1 0 0 0 0 0 0 0 # ln q (analytic)
#_size selectivity: indices mirror their fleet [P] SCRS/2026/156 Table 1
24 0 0 0
24 0 0 0
24 0 0 0
24 0 0 0
1 0 0 0
5 0 0 1
5 0 0 1
5 0 0 2
5 0 0 3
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
30 140 108 0 99 0 2 0 0 0 0 0 0 0 # SizeSel_peak_F1
-12 4 -3 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_top_F1
-2 9 5 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_ascend_F1
-2 9 4.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_descend_F1
-15 5 -15 0 99 0 -4 0 0 0 0 0 0 0 # SizeSel_start_F1
-9 9 -1.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_end_F1
30 140 108 0 99 0 2 0 0 0 0 0 0 0 # SizeSel_peak_F2
-12 4 -3 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_top_F2
-2 9 5 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_ascend_F2
-2 9 4.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_descend_F2
-15 5 -15 0 99 0 -4 0 0 0 0 0 0 0 # SizeSel_start_F2
-9 9 -1.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_end_F2
30 140 108 0 99 0 2 0 0 0 0 0 0 0 # SizeSel_peak_F3
-12 4 -3 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_top_F3
-2 9 5 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_ascend_F3
-2 9 4.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_descend_F3
-15 5 -15 0 99 0 -4 0 0 0 0 0 0 0 # SizeSel_start_F3
-9 9 -1.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_end_F3
30 140 90 0 99 0 2 0 0 0 0 0 0 0 # SizeSel_peak_F4
-12 4 -3 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_top_F4
-2 9 5 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_ascend_F4
-2 9 4.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_descend_F4
-15 5 -15 0 99 0 -4 0 0 0 0 0 0 0 # SizeSel_start_F4
-9 9 -1.5 0 99 0 4 0 0 0 0 0 0 0 # SizeSel_end_F4
60 150 103 0 99 0 2 0 0 0 0 0 0 0 # SizeSel_L50_F5
1 60 8 0 99 0 3 0 0 0 0 0 0 0 # SizeSel_width_F5
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
-1 30 -1 0 99 0 -3 0 0 0 0 0 0 0 # mirror
0 #_2D_AR1
0 #_tags
4 1 1.0257 #_Francis weight
4 2 0.6141 #_Francis weight
4 3 1.0842 #_Francis weight
4 4 0.8678 #_Francis weight
4 5 1.2121 #_Francis weight
-9999 1 0
1 #_maxlambdaphase
1 #_sd_offset
13 1 1 1000 1 #_crash penalty
-9999 1 1 1 1
0 #_extra SD reporting
999
