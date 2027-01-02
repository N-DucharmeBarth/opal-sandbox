# Builds the input data of the Atlantic bigeye model from ICCAT's public files,
# and checks them against the printed tables and figures of the reports.
# Run 00-download-iccat.r first. Writes model-files/reference/iccat/*.csv.
#
# Sources:
#   CATDIS  catch by 5x5 square and quarter, cdis5024-BET.csv (ICCAT Secretariat)
#   T2SZ    Task 2 size samples, t2sz_BET1950-2024.csv (ICCAT Secretariat)
#   SA      report of the 2025 assessment meeting
#   DP      data preparatory report, SCRS/2025/005
#   P151    assessment paper, SCRS/2025/151
#   P085    review of the size samples, SCRS/2025/085
#   SA21    report of the 2021 assessment meeting, SCRS/2021/011

library(data.table)
proj_dir = this.path::this.proj()
ref_dir = file.path(proj_dir, "case-studies/atl-bet/model-files/reference")
raw_dir = Sys.getenv("ICCAT_RAW", tools::R_user_dir("opal-sandbox-iccat", "cache"))
out_dir = file.path(ref_dir, "iccat")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
report = function(f) fread(file.path(ref_dir, "reports", f))

first_year = 1950
last_year = 2023
min_fish = 50                   # P085 p. 3
# Samples outside the central 95% of all samples were left out (P085 p. 3). The
# limits are the 2.5 and 97.5% quantiles printed in P085 Figure 10, except the
# upper one of the CV (0.476): the dots of P151 Figure 11 show samples up to
# 0.455 and none of the five between 0.467 and 0.474.
cv_range = c(0.0523, 0.465)
skew_range = c(-1.327, 3.079)
kurt_range = c(-1.531, 14.714)  # excess kurtosis
bins = seq(20, 220, by = 4)     # P151 p. 2 and Figure 9
lw_a = 2.396e-5                 # DP p. 11
lw_b = 2.9774

# ---- fleets (DP Table 8, SA Table 4, areas from SA21 Figure 3) -----------------
# area 1 north, 2 tropical, 3 south
area_of = function(lat, lon) {
  fifelse(lat < -15 | (lon > 5 & lat < 5), 3L,
          fifelse(lat > 25 | (lat > 15 & lon < -35) | lon < -60, 1L, 2L))
}
# Baitboats: DP Table 8 puts the southern area in fleet 9, but SA21 Table 20 and
# P151 Figure 1 only match when all baitboats south of 10N are in fleet 6.
# Brazil's longline is in fleet 20 in the tropics too: the areas of P151 Figure 2
# and the lengths of Figure 9 need it, though SA21 Table 20 has it in fleet 19.
assign_fleet = function(flag, gear, year, school, area, north_of_10, brazil_south = TRUE) {
  west = c("USA", "Venezuela")
  fcase(
    gear == "PS" & flag == "Ghana", 5L,
    gear == "PS" & flag %in% west, 17L,
    gear == "PS" & year <= 1985, 1L,
    gear == "PS" & year <= 1990, 2L,
    gear == "PS" & school == "FAD", 4L,
    gear == "PS", 3L,
    gear == "BB" & flag == "Ghana", 5L,
    gear == "BB" & area == 1L, 9L,
    gear == "BB" & area == 2L & north_of_10 & year <= 1980, 7L,
    gear == "BB" & area == 2L & north_of_10, 8L,
    gear == "BB", 6L,
    gear == "LL" & flag == "Japan", 9L + area,
    gear == "LL" & flag == "Chinese Taipei", 12L + area,
    gear == "LL" & flag == "Brazil" & area == 2L & brazil_south, 20L,
    gear == "LL", 17L + area,
    flag == "Brazil", 21L,
    flag %in% c("USA", "Canada", "UK-Sta Helena"), 16L,
    default = 22L)
}

# ---- catch ---------------------------------------------------------------------
cd = fread(file.path(raw_dir, "cdis5024-BET.csv"), encoding = "UTF-8")
cd = cd[YearC %between% c(first_year, last_year)]
cd[, area := area_of(yLat5ctoid, xLon5ctoid)]
cd[, fleet := assign_fleet(FlagName, GearGrp, YearC, SchoolType, area, yLat5ctoid > 10)]

# check of the areas and fleets: SA21 Table 20 has the catch of 2017-2019 by
# fleet and quarter, as shares of 59,919 t. ICCAT has revised the data since.
shares = melt(report("catch-shares-2021-table20.csv"), id.vars = "fleet_2025",
              variable.name = "q", value.name = "printed")
cd[, fleet_2021 := assign_fleet(FlagName, GearGrp, YearC, SchoolType, area, yLat5ctoid > 10, brazil_south = FALSE)]
mine = cd[YearC %in% 2017:2019, .(t = sum(Catch_t)), by = .(fleet_2025 = fleet_2021, q = paste0("q", Trimester))]
mine[, t := t / sum(t) * 59919]
shares = mine[shares, on = .(fleet_2025, q)]
ll = shares[fleet_2025 %in% c(10:15, 18:20)]
message(sprintf("2017-2019 catch shares: longline fleets differ by %.0f of %.0f t, all fleets by %.0f of %.0f t",
                ll[, sum(abs(t - printed))], ll[, sum(printed)],
                shares[, sum(abs(t - printed))], shares[, sum(printed)]))
stopifnot(ll[, sum(abs(t - printed))] < 400)

# Scale each gear to SA Table 2, which is the catch that P151 Figure 2 draws (P151
# Table 6 lists other totals in ten years). It only matters in 2022, when ICCAT
# raised the purse seine and baitboat catch of Senegal after the meeting: DP
# Table 1 has 645 and 92 t.
cd[YearC == 2022 & FlagName == "Senegal" & GearGrp == "PS", Catch_t := Catch_t * 645 / sum(Catch_t)]
cd[YearC == 2022 & FlagName == "Senegal" & GearGrp == "BB", Catch_t := Catch_t * 92 / sum(Catch_t)]
gear_total = melt(report("catch-gear-sa-table2.csv"), id.vars = "year", variable.name = "gear",
                  value.name = "printed", measure.vars = c("BB", "LL", "PS", "other"))
cd[, gear := fifelse(GearGrp == "OT", "other", GearGrp)]
cd[, catdis := sum(Catch_t), by = .(YearC, gear)]
cd = gear_total[cd, on = .(year = YearC, gear)]
gear_check = unique(cd[, .(year, gear, printed, catdis)])[order(year)]
print(gear_check[abs(printed - catdis) > 5])
stopifnot(gear_check[, all(abs(printed - catdis) < 80)])
cd[, catch_t := Catch_t * fifelse(catdis > 0 & printed > 0, printed / catdis, 1)]
catch = cd[, .(catch_t = round(sum(catch_t), 3)), keyby = .(year, quarter = Trimester, fleet)]
catch = catch[catch_t > 0]
stopifnot(catch[, sum(catch_t), by = year][report("catch-gear-sa-table2.csv"), on = "year"][, all(abs(V1 - total) < 6)])
fwrite(catch, file.path(out_dir, "catch-by-fleet.csv"))

# ---- lengths --------------------------------------------------------------------
sz = fread(file.path(raw_dir, "t2sz_BET1950-2024.csv"), encoding = "UTF-8")
sz = sz[YearC %between% c(first_year, last_year) & TimeStrata != "yy"]
sz[, quarter := fifelse(TimeStrata == "mm", (TimePeriodCatch - 1) %/% 3 + 1, TimePeriodCatch - 12)]
# centre of the square; ICCAT gives the corner nearest to 0N 0E and the quadrant
size_lat = c("1x1" = 1, "5x5" = 5, "5x10" = 5, "10x10" = 10, "10x20" = 10)
size_lon = c("1x1" = 1, "5x5" = 5, "5x10" = 10, "10x10" = 10, "10x20" = 20)
sz[, lat := fifelse(QuadID %in% c(1, 4), 1, -1) * (Lat + size_lat[GeoStrata] / 2)]
sz[, lon := fifelse(QuadID %in% c(1, 2), 1, -1) * (Lon + size_lon[GeoStrata] / 2)]
sz[, area := area_of(lat, lon)]
# 10x20 strata (mostly Japan) cross the area limits: P151 Figures 1 and 9 match
# when those south of 20S are area 3 and the rest of the tropics area 2
sz[GeoStrata == "10x20", area := fifelse(lat < -20, 3L, fifelse(lat >= 25 | lon < -60, 1L, 2L))]
# samples with only ICCAT's sampling area
north = c("BE01", "BE09", "BE10", "BE20", "BE30", "BE40", paste0("LLBE", c(40:43, 49, 50)),
          "SBY04", "SBY24", "SBY25", "SBY26")
tropical = c("BE02", "BE03", "BE08", paste0("LLBE", 44:46), "SBY02", "SBY03")
sz[is.na(area), area := fifelse(SampAreaCode %in% north, 1L, fifelse(SampAreaCode %in% tropical, 2L, 3L))]
sz[, north_of_10 := fifelse(is.na(lat), SampAreaCode %in% c("BE02", "SBY03"), lat > 10)]
sz[, fleet := assign_fleet(FlagName, GearGrpCode, YearC, SchoolTypeCode, area, north_of_10)]
# other gears: fleet 16 has US rod and reel and handline fish only (SA21 p. 338
# says rod and reel; with handline the lengths match P151 Figure 9)
sz[fleet == 16 & !(FlagName == "USA" & GearGrpCode %in% c("RR", "HL")), fleet := 22L]
# left out by the authors: South African baitboats, Ghana 1996-2008 (SA21
# p. 338), Chinese Taipei before 2007, handline Brazil and the years that P151
# Figure 1 does not show. Fleet 3 has free schools only; fleet 2 all sets (its
# yearly numbers of fish are those of P085 Table 2).
sz = sz[!(FlagName == "South Africa" & GearGrpCode == "BB") & !(fleet == 5 & YearC %in% 1996:2008) &
          !(fleet == 3 & SchoolTypeCode != "FSC") & fleet != 21]
fig1 = report("length-years-scrs151-fig1-digitised.csv")
sz = sz[fig1, on = .(fleet, YearC = year), nomatch = NULL]
# Straight fork length, measured or converted by ICCAT. US rod and reel and
# handline fish were also weighed (whole, or gutted: raised by 1.16) or measured
# along the curve; those are converted here. All other types are the same fish
# as an SFL record, or few.
sz[, len := as.numeric(ClassFrq)]
is_kg = sz$FreqTypeCode %in% c("WGT", "HGTW")
to_len = function(kg) (kg / lw_a)^(1 / lw_b)
sz[, gutted := fifelse(FreqTypeCode == "HGTW", 1.16, 1)]
sz[is_kg, len := to_len(ClassFrq * gutted)]
sz = sz[(fleet != 16 & FreqTypeCode %in% c("SFL", "WGT-SFL", "LD1-SFL")) |
          (fleet == 16 & FreqTypeCode %in% c("SFL", "CFL", "WGT", "HGTW"))]
sz = sz[len >= 20 & len <= 300]   # P085 p. 3

# Fish that the file holds twice. The authors kept them (their numbers of fish for
# 1978, P085 Table 2, include the Japanese copies), so they stay in n; they are
# left out of n_corrected (Nr1).
sz[, Nr1 := as.numeric(Nr)]
# Japan 1977-1978: the 10x20 squares repeat fish of the 5x10 squares
japan = sz$FlagName == "Japan" & sz$YearC %in% 1977:1978 & sz$GeoStrata %in% c("5x10", "10x20")
sz[japan, Nr1 := {
  big = GeoStrata == "10x20"
  copies = min(sum(Nr[big]), sum(Nr[!big]))
  if (copies > 0) fifelse(big, Nr * (1 - copies / sum(Nr[big])), as.numeric(Nr)) else as.numeric(Nr)
}, by = .(YearC, GearGrpCode, TimeStrata, TimePeriodCatch, ClassFrq, SzInterval)]
# Venezuela's purse seine 1994-1995: samples of one month with identical counts
sz[, stratum := .GRP, by = .(FlagName, GearGrpCode, YearC, InProcID, StrataID)]
setorder(sz, stratum, ClassFrq, Nr)
venezuela = sz$FlagName == "Venezuela" & sz$GearGrpCode == "PS" & sz$YearC %in% 1994:1995
sig = sz[venezuela, .(counts = paste(ClassFrq, Nr, collapse = ";"), fish = sum(Nr)), by = .(stratum, YearC, TimePeriodCatch)]
copy = sig[duplicated(sig, by = c("YearC", "TimePeriodCatch", "counts")) & fish >= 20, stratum]
sz[stratum %in% copy, Nr1 := 0]
print(sz[Nr1 < Nr, .(copies = round(sum(Nr - Nr1))), keyby = .(year = YearC, FlagName, GearGrpCode)])

# "as_authors": the class label is taken as the length, whatever limit it names
# (this reproduces P151 Figure 9). "corrected": without copies; fish are spread evenly over
# their size class, whose limits follow from FreqsGroup (ll lower limit, cp
# centre, ul upper limit), and then binned.
to_bin = function(x) pmin(pmax(floor(x / 4 + 1e-9) * 4, bins[1]), max(bins))
as_authors = sz[, .(n = sum(Nr)), by = .(fleet, year = YearC, quarter, length_bin = to_bin(len))]
# mean, CV, skewness and excess kurtosis of the lengths of each sample
moments = sz[, {
  w = as.numeric(Nr) / sum(Nr)
  m = sum(w * len)
  s = sqrt(sum(w * (len - m)^2))
  .(cv = s / m, skew = sum(w * ((len - m) / s)^3), kurt = sum(w * ((len - m) / s)^4) - 3)
}, by = .(fleet, year = YearC, quarter)]
sz = sz[, .(Nr = sum(Nr1)), by = .(fleet, YearC, quarter, ClassFrq, SzInterval, FreqsGroup, FreqTypeCode, gutted)]
sz[, lower := fcase(FreqsGroup %like% "ul", as.numeric(ClassFrq - SzInterval),
                    FreqsGroup %like% "cp", ClassFrq - SzInterval / 2, default = as.numeric(ClassFrq))]
n_part = 10L
corrected = rbindlist(lapply(seq_len(n_part), function(i) sz[, {
  x = pmax(lower + (i - 0.5) / n_part * SzInterval, 0)
  .(fleet, year = YearC, quarter, n = Nr / n_part,
    length_bin = to_bin(fifelse(FreqTypeCode %in% c("WGT", "HGTW"), to_len(x * gutted), x)))
}]))[, .(n = sum(n)), by = .(fleet, year, quarter, length_bin)]

# Samples of 50 fish or more (20 in fleet 16) that are not outliers; a year of
# Figure 1 that has none gets its largest quarter.
as_authors[, n_fish := sum(n), by = .(fleet, year, quarter)]
sample_n = unique(as_authors[, .(fleet, year, quarter, n_fish)])
sample_n = moments[sample_n, on = .(fleet, year, quarter)]
sample_n[, use := n_fish >= fifelse(fleet == 16, 20, min_fish) & cv %between% cv_range &
           skew %between% skew_range & kurt %between% kurt_range]
sample_n[is.na(use), use := FALSE]
sample_n[, use := use | (!any(use) & n_fish == max(n_fish)), by = .(fleet, year)]
sample_n = sample_n[use == TRUE]
comps = as_authors[sample_n[, .(fleet, year, quarter)], on = .(fleet, year, quarter)]
comps = merge(comps[, .(fleet, year, quarter, length_bin, n_fish, n)],
              corrected[sample_n[, .(fleet, year, quarter)], on = .(fleet, year, quarter)][
                , .(fleet, year, quarter, length_bin, n_corrected = n)],
              by = c("fleet", "year", "quarter", "length_bin"), all = TRUE)
comps[, n_fish := max(n_fish, na.rm = TRUE), by = .(fleet, year, quarter)]
comps[is.na(n), n := 0][is.na(n_corrected), n_corrected := 0]
setkey(comps, fleet, year, quarter, length_bin)
fwrite(comps[, .(fleet, year, quarter, n_fish, length_bin, n, n_corrected = round(n_corrected, 1))],
       file.path(out_dir, "length-comps.csv"))
missing = fig1[!sample_n, on = .(fleet, year)]
if (nrow(missing)) print(missing)

# Francis weights implied by "Sum of N adj." in P151 Figure 9 (N input = ln n)
fleets = report("fleets-sa-table4.csv")
ln_n = sample_n[, .(n_samples = .N, sum_ln_n = sum(log(n_fish))), keyby = fleet]
francis = ln_n[fleets[, .(fleet, sum_n_adj = sum_n_adj_fig9)], on = "fleet", nomatch = NULL]
francis[, weight := sum_n_adj / sum_ln_n]
fwrite(francis[, lapply(.SD, round, 4)], file.path(out_dir, "length-comp-weights.csv"))

# ---- check the pooled lengths against P151 Figure 9 --------------------------------
# The digitised value is the top of the drawn line within 1.5 cm of the bin, so
# only what lies outside the range of our own line there counts as a difference.
fig9 = report("length-comp-scrs151-fig9-digitised.csv")
pooled = function(col) {
  p = comps[, .(p = sum(get(col) / n_fish * log(n_fish))), by = .(fleet, length_bin)][, p := p / sum(p), by = fleet]
  p = p[CJ(fleet = unique(fig9$fleet), length_bin = bins), on = .(fleet, length_bin)]
  p[is.na(p), p := 0]
  p[fig9, on = .(fleet, length_bin), drawn := proportion]
  p[, {
    lo = approx(length_bin, p, length_bin - 1.5, rule = 2)$y
    hi = approx(length_bin, p, length_bin + 1.5, rule = 2)$y
    miss = pmax(drawn - pmax(lo, hi, p), 0) + pmax(pmin(lo, hi, p) - drawn, 0)
    .(max_diff = max(miss), sum_diff = sum(miss))
  }, by = fleet]
}
chk = merge(pooled("n"), pooled("n_corrected"), by = "fleet", suffixes = c("_as_authors", "_corrected"))
chk = francis[chk, on = "fleet"]
print(chk[, lapply(.SD, round, 3)])
fwrite(chk[, lapply(.SD, round, 4)], file.path(out_dir, "length-comps-check.csv"))
