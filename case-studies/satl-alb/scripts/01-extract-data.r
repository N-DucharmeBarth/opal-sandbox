# Builds the input data of the South Atlantic albacore model from ICCAT's public
# files, and checks them against the printed tables and figures of the reports.
# Run 00-download-iccat.r first. Writes model-files/reference/iccat/*.csv.
#
# Sources:
#   T1NC  Task 1 nominal catch, t1nc-20260129_ALL.xlsx (ICCAT Secretariat)
#   T2SZ  Task 2 size samples, t2sz_ALB1950-2024.csv (ICCAT Secretariat)
#   DP    data preparatory report, SCRS/2026/005
#   P156  assessment paper, Kikuchi et al., SCRS/2026/156

library(data.table)
proj_dir = this.path::this.proj()
ref_dir = file.path(proj_dir, "case-studies/satl-alb/model-files/reference")
raw_dir = Sys.getenv("ICCAT_RAW", tools::R_user_dir("opal-sandbox-iccat", "cache"))
out_dir = file.path(ref_dir, "iccat")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

first_year = 1956
last_year = 2024
min_fish = 250                  # P156 p. 4
bins = seq(15, 160, by = 5)     # P156 p. 4
lw_a = 1.3718e-5                # DP Table 3
lw_b = 3.0973

# ---- fleets (P156 Table 1) ---------------------------------------------------
# P156 lists Brazil "SU" (surface, GearCode SURF, GearGrp UN) under fleet 3, but
# its Figure 2 has those catches (1977-1988, 0-143 t) in fleet 5; so do we.
assign_fleet = function(flag, gear) {
  # fleet 2: the flags of P156 Table 1, plus the size samples of "Mixed flags
  # (KR+PA)" (1975-1987), without which P156 Figure 1 cannot be reproduced, and
  # 19 fish of Venezuela and Liberia
  f2_ll = c("Japan", "China PR", "EU-España", "EU-Portugal", "USA", "Philippines",
            "St Vincent and Grenadines", "Vanuatu", "Honduras", "NEI (Flag related)",
            "Côte d'Ivoire", "Great Britain", "Seychelles", "UK-Sta Helena", "Angola",
            "Senegal", "Trinidad and Tobago", "Mixed flags (KR+PA)", "Venezuela", "Liberia")
  f3_ll = c("Brazil", "Uruguay", "Namibia", "Panama", "South Africa",
            "Argentina", "Belize", "Cambodia", "Cuba")
  unknown = setdiff(flag[gear == "LL"], c(f2_ll, f3_ll, "Chinese Taipei", "Korea Rep"))
  if (length(unknown)) stop("longline flag without a fleet: ", toString(unknown))
  fcase(
    gear == "LL" & flag %in% c("Chinese Taipei", "Korea Rep"), 1L,
    gear == "LL" & flag %in% f3_ll, 3L,
    gear == "UN" & flag %in% c("South Africa", "Argentina", "Cuba"), 3L,
    gear == "TW" & flag == "Argentina", 3L,
    gear == "LL", 2L,
    gear %in% c("BB", "HL", "PS", "RR", "SP") & flag == "South Africa", 4L,
    gear == "BB" & flag == "Namibia", 4L,
    default = 5L)
}

# ---- catch -------------------------------------------------------------------
t1 = as.data.table(readxl::read_excel(file.path(raw_dir, "t1nc-20260129_ALL.xlsx"),
                                      sheet = "Data", guess_max = 2e5))
t1 = t1[Species == "ALB" & Stock == "ATS" & YearC %between% c(first_year, last_year) &
          CatchTypeCode != "DL"]
t1[, fleet := assign_fleet(FlagName, GearGrp)]
catch = t1[, .(catch_t = sum(Qty_t)), keyby = .(year = YearC, fleet)]
catch = catch[CJ(year = first_year:last_year, fleet = 1:5), on = .(year, fleet)]
catch[is.na(catch_t), catch_t := 0]
catch[, source := "T1NC 2026-01-29"]

# The assessment used DP Table 4, which equals T1NC except in 2023 (10 t less)
# and 2024 (340 t less). The report's 2022-2024 mean, 21,840 t (SCRS/2026/010
# p. 6), is that of Table 4. P156 Figure 2 has the 2024 difference in fleet 2.
printed = fread(file.path(ref_dir, "reports/catch-total-dp-table4.csv"))
total = catch[, .(t1nc = sum(catch_t)), by = year][printed, on = "year", nomatch = NULL]
total[, diff := t1nc - catch_t]
stopifnot(total[year < 2023, all(abs(diff) <= 1)],
          abs(mean(printed[year >= 2022, catch_t]) - 21840) < 0.5)
adj = total[year >= 2023]
for (k in seq_len(nrow(adj)))
  catch[year == adj$year[k] & fleet == 2,
        `:=`(catch_t = catch_t - adj$diff[k],
             source = "T1NC 2026-01-29, lowered to the total of DP Table 4")]
# initial equilibrium catch of fleet 2: P156 p. 4 prints 2,696.2 t
stopifnot(abs(catch[fleet == 2 & year <= 1960, mean(catch_t)] - 2696.2) < 0.05)
catch[, catch_t := round(catch_t, 3)]
fwrite(catch, file.path(out_dir, "catch-by-fleet.csv"))

# ---- lengths -----------------------------------------------------------------
sz = fread(file.path(raw_dir, "t2sz_ALB1950-2024.csv"), encoding = "UTF-8")
sz = sz[Stock == "ATS" & YearC %between% c(first_year, last_year)]
sz[, fleet := assign_fleet(FlagName, GearGrpCode)]
# Straight fork length, and US weights that ICCAT converted to it (WGT-SFL).
# Korean weights (1973-1976) are converted here: P156 has a 1973 sample for
# fleet 1 and these are the only fish of that year. Left out: the US weights
# (the same fish as WGT-SFL), Uruguay's first dorsal lengths (LD1), and 350 fish
# in total, curved fork or gutted weight.
korea = sz$FreqTypeCode == "WGT" & sz$FlagName == "Korea Rep"
sz[, len := as.numeric(ClassFrq)]
sz[korea, len := (ClassFrq / lw_a)^(1 / lw_b)]
sz = sz[FreqTypeCode %in% c("SFL", "WGT-SFL") | korea]

# South African baitboat fish that ICCAT's file holds twice: 1985-1988 again as
# gear UN (label 1 cm lower), which goes to fleet 3, and 1994-1999 again in 2 cm
# classes. P156 kept the first kind (its Figure 5 has small fish in fleet 3 in
# those years); whether it kept the second cannot be seen.
sz[, duplicate := FlagName == "South Africa" &
     ((GearGrpCode == "UN" & YearC %in% 1985:1988) |
        (GearGrpCode == "BB" & YearC %in% 1994:1999 & SzInterval == 2))]

# "as_authors": the class label is taken as the length, whatever limit it names
# (this reproduces P156 Figure 4). "class_limits": fish are spread evenly over
# their size class, whose limits follow from FreqsGroup (ll lower limit, cp
# centre, ul upper limit; un unknown, taken as lower), and then binned.
to_bin = function(x) pmin(pmax(floor(x / 5 + 1e-9) * 5, bins[1]), max(bins))
as_authors = sz[, .(n = sum(Nr)), by = .(fleet, year = YearC, length_bin = to_bin(len))]

lower = sz[, fcase(FreqsGroup == "cm (ul)", len - SzInterval,
                   FreqsGroup == "cm (cp)", len - SzInterval / 2, default = len)]
is_kg = startsWith(sz$FreqsGroup, "kg")
n_part = 10L
parts = rbindlist(lapply(seq_len(n_part), function(i) {
  x = lower + (i - 0.5) / n_part * sz$SzInterval
  x[is_kg] = ((sz$ClassFrq[is_kg] + (i - 0.5) / n_part * sz$SzInterval[is_kg]) / lw_a)^(1 / lw_b)
  data.table(fleet = sz$fleet, year = sz$YearC, length_bin = to_bin(x), n = sz$Nr / n_part,
             duplicate = sz$duplicate)
}))
class_limits = parts[, .(n = sum(n)), by = .(fleet, year, length_bin)]

# Samples in T2SZ that P156 Figure 1 does not show, reason not given.
not_used = data.table(fleet = c(2, 3, 4, 5, 5), year = c(1995, 1995, 2023, 1981, 1999),
                      in_paper = FALSE)
finish = function(x) {
  x = x[CJ(fleet, year, length_bin = bins, unique = TRUE), on = .(fleet, year, length_bin)]
  x[is.na(n), n := 0]
  x[, n_fish := sum(n), by = .(fleet, year)]
  x = x[n_fish >= min_fish]
  x = not_used[x, on = .(fleet, year)]
  x[is.na(in_paper), in_paper := TRUE]
  x[, .(fleet, year, length_bin, n = round(n, 2), n_fish = round(n_fish, 2), in_paper)]
}
comps = merge(finish(as_authors), finish(class_limits)[, .(fleet, year, length_bin, n_class_limits = n)],
              by = c("fleet", "year", "length_bin"))
setkey(comps, fleet, year, length_bin)
# corrected data: class limits respected, duplicated fish counted once
corrected = finish(parts[duplicate == FALSE, .(n = sum(n)), by = .(fleet, year, length_bin)])
fwrite(corrected, file.path(out_dir, "length-comps-corrected.csv"))
fwrite(comps, file.path(out_dir, "length-comps.csv"))

# Francis weights implied by "Sum of N adj." in P156 Figure 4 (N input = ln n)
n_adj = data.table(fleet = 1:5, sum_n_adj = c(571.6, 250.2, 413.9, 296, 128.4))
ln_n = unique(comps[in_paper == TRUE, .(fleet, year, n_fish)])[, .(n_years = .N, sum_ln_n = sum(log(n_fish))), by = fleet]
francis = ln_n[n_adj, on = "fleet"][, weight := sum_n_adj / sum_ln_n]
fwrite(francis[, lapply(.SD, round, 4)], file.path(out_dir, "length-comp-weights.csv"))

# ---- check the pooled lengths against P156 Figure 4 ----------------------------
fig4 = fread(file.path(ref_dir, "reports/length-comp-scrs156-fig4-digitised.csv"))
pool = function(col) {
  x = comps[in_paper == TRUE, .(fleet, year, length_bin, p = get(col) / n_fish, w = log(n_fish))]
  x[, .(p = sum(p * w) / sum(w)), by = .(fleet, length_bin)]
}
chk = pool("n")[pool("n_class_limits"), on = .(fleet, length_bin)][fig4, on = .(fleet, length_bin)]
chk = chk[, .(max_diff_as_authors = max(abs(p - proportion)),
              max_diff_class_limits = max(abs(i.p - proportion))), by = fleet]
print(chk)
print(francis)
stopifnot(chk$max_diff_as_authors < 0.02)

# ---- indices (DP Table 9; CVs raised to 0.2, DP p. 11) -------------------------
idx = fread(file.path(ref_dir, "reports/indices-dp-table9.csv"))
idx = idx[year <= last_year & index != "NAM_LL"]
idx[, `:=`(cv_used = pmax(cv, 0.2), in_reference_model = index != "JPN_LL_TB1")]
fwrite(idx, file.path(out_dir, "indices.csv"))
