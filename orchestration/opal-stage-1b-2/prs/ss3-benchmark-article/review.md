# Review of "opal benchmarked against SS3: v0.2.9003"

Article: `vignettes/opal-ss3-benchmark.qmd`, fork branch `tmp-ss3-benchmark-article`
8fc0dd78, and the rendered HTML of `claude/opal-1b-orchestrator-2`. Report only; nothing in
opal was changed. Scripts of the checks: `review-scripts/` (they load the workspace left by
running the article's chunks).

## The three questions, in short

1. **Useful: mostly.** The answer is in the first screen (at 1280 x 800 the three bullets of
   "In short" are all visible). The checklist says what to do but not how or where to look
   (finding 4). The shown code cannot be run as shown (finding 3).
2. **Readable: yes.** 1,439 words, 2 figures, 2 tables, about 6 screens; I would not stop
   before the end. The calculation and the fit are kept apart, with one gap: the fit section
   gives "the calculation" 4 points without saying why that is not the 2.7% of the first
   section (finding 1), and one caption says "calculated" of a fit (finding 8).
3. **True: every number on the page recomputes.** All chunks run in 15 s without error on
   8fc0dd78. Two statements say more than was tested (findings 1 and 5) and one assumption
   of the page's own fit is not mentioned (finding 2).

## What was recomputed

| Statement | Page | Recomputed |
| --- | --- | --- |
| Calculation, mean and largest | 2.7%, 6.0% | 1.0272, 1.0600 |
| Default choices | 1.028 (0.998 to 1.062) | 1.0276 (0.9978 to 1.0619) |
| Catch only, sizes only | 2.1% below, 4.5% above | 0.9786, 1.0452 |
| Both, in every year | within 0.1% | 0.9991 to 1.0000 |
| Fits over SS3 | 1.14, 1.10, 1.04 | 1.1408, 1.1031, 1.0423 |
| Fits over the truth, and SS3 | 1.05, 1.02, 0.96, 0.92 | 1.0547, 1.0198, 0.9636, 0.9246 |
| Starting points at the minimum | 8 of 8 | 8 of 8, all pass the check |
| B0 within 2 units, and ratio | 3,900 to 5,100 t, 1.10 to 1.19 | same, from `stored$held` |
| "Largest around 1990" | | highest ratio 1991; highest harvest rate 1994 (9.4% of the stock); correlation of the two by year 0.79 |
| SS3 index standard error, years | 0.0001, to 2048 | 1e-04, 1949 to 2048 |

The rows of the test model and the two fits "with opal's engine changed" come from the stored
file; I could compare them with the text but not make them again in the time.

## Findings, ranked

### 1. The split "4 points calculation, 6 points index error" depends on the order (true)

The page changes the timing first (1.141 -> 1.103) and the index error second (-> 1.042). I
made the other first step, which opal can do today: the page's own fit with the index SD at
0.005 instead of 0.1 (`review-scripts/chk3.R`; passes the check).

| Step | Page's order | Other order |
| --- | --- | --- |
| opal today, SD 0.1 | 1.141 | 1.141 |
| first change | timing: 1.103 | SD 0.005: 1.110 |
| both | 1.042 | 1.042 |
| **calculation** | **4 points** | **7 points** |
| **index error** | **6 points** | **3 points** |

So the calculation is between 4 and 7 of the 14 points, and "Most of this is not the
calculation" ("In short") holds in one order only: in the other it is half. The reader who
remembers 2.7% from the first section will also ask why it is 4 here. Proposed:

> In short: "**The fit:** opal's estimate is 14% above that of SS3. The calculation is 4 to
> 7 points of this; the rest comes from what the two models were told about the data."
>
> The fit: "* **The calculation** accounts for 4 to 7 points, depending on whether it is
> changed before or after the index error. It is more than the 2.7% above because a fit
> also moves the estimates: here the selectivity, recruitment and scale change with the
> timing. * **The assumed error of the indices** accounts for 3 to 6 points. ..."

A row "opal, indices taken as almost exact (SD 0.005)" = 1.11 (1.03 over the truth) in
@tbl-fit would show it, and it is a row that opal can calculate on the page.

### 2. The page's fit does not make the recruitment bias adjustment the same (true, useful)

Point 5 of the checklist says to make it the same. The page's own fit has it at 0 in all 75
years (it is carried over from `with_ss3_numbers()`, where it is right), and at 1 for all
initial ages. The SS3 model has a ramp from 0.38 to 0.87 and 0 to 0.36. I fitted with the
SS3 values (`review-scripts/chk2.R`, from `opaka_quickstart_inputs()$data`):

| Bias adjustment | Over SS3 | B0 (t) |
| --- | --- | --- |
| as on the page | 1.141 | 4,476 |
| SS3's ramp for the years | 1.147 | 4,908 |
| and SS3's values for the initial ages | 1.152 | 4,776 |

It does not explain the difference in spawning biomass (half a point, the other way), so
the page's conclusion stands. It does move unfished biomass by 10%, and the page quotes
"the best is 4,476 t" where a reader will set it against the 4,786 t of SS3. Proposed, after
the three bullets:

> "We left the recruitment bias adjustment at 0 in opal; SS3 used up to 0.87. With the SS3
> values the mean ratio is 1.15 and not 1.14, so this is not a reason either, but unfished
> spawning biomass goes from 4,476 t to 4,908 t (SS3: 4,786 t). Compare spawning biomass by
> year, not unfished biomass, until this setting is the same."

Then the third bullet can say that two things were tested and excluded, which is stronger
than "the largest known difference is the data", a reason that was not tested. Its wording
should say so: "We have not tested this."

### 3. The shown code does not run (useful)

I ran the two folded chunks alone in a new session. They stop at `opaka_truth` (no
`library(opal)` is shown) and then at `object 'ss3' not found`: `ss3` (`ss3$B0`,
`ss3$numbers_1949`, `ss3$recruits`) and `stored` are made only in the hidden set-up chunk.
Proposed: show at the top of the first folded chunk

```r
library(opal)
stored <- readRDS(system.file("extdata", "opaka_ss3_benchmark.rds", package = "opal"))
ss3 <- stored$ss3   # B0, numbers at age in 1949, recruits and spawning biomass of the SS3 model
```

and say once in the text that these four are read from the SS3 report. Smaller, same code:
`to_fit()` has an argument `sd_log` that it does not use; `length`, `names`, `index` and
`fitted` are also R functions; 14 of 71 shown lines are over 90 characters (110 at most) and
both blocks scroll sideways at 1280 px (194 and 150 px). The fit chunk ends without the
call that fits; add
`fitted <- opal_fit(opal_obj(opal_setup(to_fit(matched$cfg), engine = "event_walk")))`.
The hidden call has `newton_steps = 5L`; if the fit needs it to pass the check, show it.

### 4. The checklist says what, not where (useful)

A reader with their own SS3 model needs, for points 1, 3 and 4, the places of the numbers.
Proposed additions (the r4ss names should be checked by the author):

> 1. "... SS3: `endgrowth$Len_Beg` of `r4ss::SS_output()`."
> 3. "... SS3: `SSB_unfished` over `Recr_unfished` in `derived_quants`."
> 4. "... SS3: numbers at age at the start of the first year (`natage`, "B" rows) and
>    `recruit$pred_recr`. The folded code above shows how they go into opal:
>    `initial_state(deviations = )` and fixed `recruitment_deviation`."

Point 2 could give the reason in four words ("5 cm bins: +x%"), and a last line the size to
expect: "After points 1 to 4, expect a few percent from the timing of the catch until
stage 6 (2.7% here, at a harvest rate of at most 9% a year)."

### 5. "So expect more than 2.7% for a stock that is fished harder" (true)

One stock shows that the difference by year follows the harvest rate (correlation 0.79; the
peaks are three years apart). It does not show what another stock gives: the two effects have
opposite signs (-2.1% and +4.5%) and their balance depends on growth, selectivity and M, so
the sum could be smaller, or negative. The useful fact that is missing is how lightly this
stock is fished. Proposed:

> "It is largest around 1990, when the catch was largest relative to the stock, about 9% of
> it in a year. A stock that is fished harder will probably show more, but the two effects
> have opposite signs and we have tested one stock only."

### 6. Title and page disagree on the version (true)

The title says v0.2.9003; the last section prints "rendered with opal 0.2.9002"
(`DESCRIPTION` of the branch). The brief asks for a stop or a test on this; the page stops
only when the numbers move. Either is defensible, but the reader sees two versions. Proposed:
bump `DESCRIPTION` with this change, and add
`stopifnot(packageVersion("opal") >= stored$title_version)` next to the other stop.

### 7. "2 units of log-likelihood" (true, small)

The objective has the penalties of the recruitment deviations and the priors in it.
Proposed: "the objective is worse by 2 or less". The bounds are interpolated between seven
held values; "about" is there already, good.

### 8. Words (readable, small)

* Caption of @tbl-fit: "The first row is calculated on this page" -> "is fitted on this
  page". "Calculation" should stay the word of the first question only.
* @tbl-calculation: rows 3 to 6 do not name their model. "test model: catch in the middle
  of the year", or a rule between opal's rows and the others.
* "Catch and sizes work against each other": the two numbers read more easily in the order
  of the table (catch -2.1%, sizes +4.5%).
* "No change of opal removes this, and none should": add the five words that answer the
  reader's next question, "you can give opal the same value" (and with finding 1 the page
  shows it).
* "What this does not show", second bullet: SS3 made the data, and the opal estimate is
  nearer the truth here (1.05 against 0.92); the page says rightly that this does not rank
  them. It could add the one reason a reader can check: the SS3 fit had 100 years and exact
  indices, opal 75 years and a standard error of 0.1.

## What is good

The two questions and their answers in the first screen; the table where one change at a
time is visible; "by luck" for the default choices; the B0 range that tells the reader what
a few points are worth; "What this does not show". The length is right.

## Second look: e491d66c

Rendered here in 33 s with the branch installed; the page's own stops pass, including the
new fit at a standard error of 0.0001. 1,701 words, 5,289 px (was 1,439 and 4,762); "In
short" still ends inside the first screen (576 px of 800). Findings 2, 3, 4, 5, 7 and 8 of
the first look are taken up. Finding 6: the page still prints "rendered with opal 0.2.9002"
under a title with 0.2.9003 (a change is announced).

The new numbers agree with the stored table (`stored$fits`, `review-scripts/chk4.R`):
1.15, 1.31, 1.11, 1.01, 1.01; objective 1,942 - 1,224 = 718; about 4 points for the timing
at 0.1 (1.148 - 1.111).

### A. The 31% is not a steady number; it should not stand as a result (true)

The stored table has the whole path of standard errors, and it says more than the page:

| Standard error | 0.1 | 0.03 | 0.01 | 0.005 | 0.002 | 0.001 | 0.0005 | 0.0002 | 0.0001 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| opal, 75 years | 1.15 | 1.13 | 1.12 | 1.12 | 1.13 | 1.18 | 1.23 | 1.28 | 1.31 |
| opal, 100 years | 1.14 | 1.13 | 1.12 | 1.12 | 1.15 | 1.19 | 1.24 | 1.15 | **0.92** |
| test, 75 years | 1.11 | 1.10 | 1.07 | 1.05 | 1.01 | 1.00 | 1.00 | 1.00 | 1.01 |
| test, 100 years | 1.10 | 1.09 | 1.07 | 1.04 | 1.01 | 0.99 | 0.99 | 1.00 | 1.01 |

1. "To change only the standard error makes the difference larger" is true at 0.0001 and
   false down to 0.002: there it makes it smaller (1.15 -> 1.12). This is why my fit at
   0.005 gave 1.11. A reader's SS3 model has 0.05 to 0.3, so for them the sentence is wrong
   in direction.
2. At 0.0001 today's opal gives 1.31 with 75 years and 0.92 with 100. So "the years of data
   hardly matter here" holds for the test model only, and the 1.31 is the answer of a fit
   under strain, not a size to remember. (From opal's default start this fit also fails the
   check, largest gradient 112; the page starts it from the stored estimates, which is fine
   but shows the same thing.)
3. What the table does show, steadily, is that the timing matters more as the indices get
   tighter: 4 points at 0.1, 7 at 0.005, 12 at 0.002, and no steady answer below that
   without it. That is the plain form of "the two cannot be counted separately".

### B. "The fit": proposed wording

The section is easy to follow up to the three bullets. "The two cannot be counted
separately" made me stop: the reader expects shares and is told there are none, before
seeing why. "At the cost of everything else" does not say of what, and "718 worse" has no
scale for the reader. Proposed bullets:

> * **With the time of the year and the standard error of SS3, the estimates agree**, to
>   1%. Of the 15%, about one point is left.
> * **The tighter the indices, the more the time of the catch matters.** At a standard
>   error of 0.1 it is 4 of the 15 points; at 0.005 it is 7. At the 0.0001 of SS3, opal
>   with the catch at the start of the year cannot follow the indices and fit the length
>   compositions as well: its estimate goes to 31% above SS3, and to 8% below when 25 more
>   years are added. So there is no share of the 15% for each of the two.
> * **The years of data hardly matter** once the catch is in the middle of the year: with
>   the data to 2048 the estimate for 1949 to 2023 changes by less than one point.

@tbl-fit would carry this at a glance as a two-by-two table (rows: catch at the start,
opal; catch in the middle, test. Columns: standard error 0.1; 0.0001), with SS3 and the
100 years in the caption or a last line. Six rows in a list make the reader do the
crossing.

### C. "In short" and the checklist for a reader who stops there

"In short", third bullet: right, and "Neither alone removes the difference" is true. It is
long for the first screen (59 words) and ends on "is within 1%" without "of SS3".
Proposed:

> **The fit:** opal's estimate is 15% above that of SS3. Two things explain it together:
> opal takes the catch at the start of the year, and SS3 was told that its indices are
> almost exact. With both as in SS3, a test version of opal's engine is within 1% of SS3.

Checklist: right for that reader. Two remarks. Point 5's last sentence should give the
size, from the table above: "do not expect opal to follow an index with a standard error
below about 0.002; above that it made a few points here." Point 4's "Expect a few percent"
and point 5's sentence both begin "until opal has catch within the year"; once is enough if
the second says "(as in point 4)". The r4ss names are as I know them (`endgrowth$Len_Beg`,
`lbinspop`, `natage` with `Beg/Mid`, `recruit$pred_recr`, `derived_quants`); I could not
check them against an SS3 report here. Older SS3 versions call `SSB_unfished` `SSB_Virgin`.

### D. What to cut (about 250 words, back to 1,450)

1. **The paragraph on unfished biomass held at a range of values** (85 words). Its lesson,
   "a few points between two fits mean little", was needed when 4 points were unexplained.
   Now one point is left and the reader does not need it. Keep one sentence after the
   bullets: "One point is within what these data can tell: with unfished biomass anywhere
   from 4,400 to 5,700 t the objective is worse by 2 or less."
2. **"What is planned", last three sentences** and **the paragraph after the bullets of
   the fit** ("The planned work changes the first of the two...") say the same. Keep the
   second, end the first at "the last row. They are plans, without a date here."
3. **"Because the data are simulated ... and of nothing else."** (30 words): into the
   caption of @tbl-fit: "The truth is the spawning biomass of the simulation."
4. **The bullet "Continuous fishing mortality hardly matters here"** (17 words): the last
   row of @tbl-calculation says it; add "(continuous fishing mortality changes nothing)"
   to the bullet before.
5. **The closing paragraph of the fit** can end after "SS3 8% below it": add instead the
   one fact the table now has, "With the settings of SS3 the test model is 7% below, as
   SS3 is", which says better than "this does not rank the programs" why the sign means
   nothing.
6. "How this page was made": "The indices are those that the SS3 model was given, without
   observation error, and not those of `opaka_data`" belongs where the standard error is
   first named in "The fit"; it is the reason for the 0.0001 and the reader needs it there.
