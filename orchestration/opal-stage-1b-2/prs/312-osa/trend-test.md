# Test of a linear trend in the recruitment deviations, by simulation

For the plot that #311 builds. Script `study/trend.R`, table by `study/trsum.R`. Small model: 30 years, one index, one fleet with 50 fish a year, sigma_R 0.6, independent deviations; B0, catchability and selectivity estimated. Years with an SE below 0.8 sigma_R (28 of 30 on average). Share of data sets (%) with p below 0.1:

| Test | The model is true (200 sets) | Catchability +3% a year (100) | +6% a year (100) |
|---|---|---|---|
| t-test, penalised estimates | 12.5 | 48 | 91 |
| t-test, Laplace estimates | 12.5 | 49 | 91 |
| AR(1), penalised estimates | 15 | 49 | 91 |
| AR(1), Laplace estimates | 15 | 49 | 92 |
| t-test, drawn deviations (all years) | 10 | 25 | 61 |
| AR(1), drawn deviations | 12.5 | 24 | 62 |

Uncertain by about 2.5 points at 200 sets and 5 at 100. Not tested: deviations that are correlated in truth, where the t-test must give more false alarms; years with little data; sigma_R estimated.

# A slow drift in late years only

40 years, catchability +2% a year, 51 data sets, true fixed effects (`study/drift-late-years.R`, `study/drsum.R`). Share (%) in which a 5% test finds it:

| Residuals | All 40 years | Last 30 | Last 20 | Last 10 |
|---|---|---|---|---|
| Exact, mean | 100 | 100 | 100 | 94 |
| Exact, SDNR | 55 | 67 | 55 | 45 |
| Fast, mean | 22 | 27 | 24 | 22 |
| Fast, SDNR | 4 | 2 | 8 | 10 |
