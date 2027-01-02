# Brief: website article "opal benchmarked against SS3: v0.2.9003"

Decided by the project lead, 2027-01-02: a short article for the website, this title (with the version it was made with), then a review by Fable; it names the planned work that should remove nearly all of the remaining 2 to 3%. It does not hold up the pre-release.

**For whom:** an assessment scientist who knows Stock Synthesis and asks whether opal gives the same. Plain words, short: aim at 10 minutes of reading, 4 figures or tables at most, no history of opal.

**Source:** `prs/433-opakapaka-example/study/gap/` (README, scripts, results), the SS3 runs in `prs/433-opakapaka-example/ss3/`. File `vignettes/opal-ss3-benchmark.qmd`, without the version in its name; in `_pkgdown.yml` under "Case studies". New engine. Branch `tmp-ss3-benchmark-article` on `tmp-433-on-chain` (the article needs the corrected example).

**Sections**
1. **In short** (the answer first): with SS3's numbers put in, opal's spawning biomass is within 2 to 3%; every part of that is known; fitted results differ more, and why.
2. **The calculation**, at SS3's estimates: the table of one change at a time. Say what is held fixed (numbers of the first year, recruits). Catch timing and the size of the fish work against each other: one alone is worse than neither.
3. **What is planned:** taking catch and observations within the year, with the size of the fish at that time (DESIGN, stage 6), brings the difference to about 0.2% in the study; continuous F (stage 10) gives the same as one catch in the middle of the year to 0.1% here. The width of the length bins is the user's choice today. Planned, not promised: no dates. Say that this closes the gap of the *calculation* only.
4. **The fit:** why estimates still differ: the SE of the indices, years of data, how weakly these data determine the scale (B0 4,100 to 5,200 within 2 units). Against the truth, both programs. Starts: compare multistart fits.
5. **Comparing your own model:** a checklist of five or six lines.
6. **What this does not show:** one simulated data set, made by SS3 with its own rules. So it says nothing on which is nearer the truth for a real stock. Name the other comparison on the site (Indian Ocean yellowfin).

**Rules**
* Every number in the text comes from code or from a stored result that a script in `data-raw/` or `dev/` makes; say which. What opal does today is calculated when the article is rendered (`packageVersion("opal")` must agree with the title, with a test or a stop). The study's small model and changed tables are not opal: their results are stored and called "a test model with SS3's choices".
* Render time below two minutes; no warning or message left in the output without a reason.
* No claim beyond the study; "the truth" is that of the simulation, said once clearly.
* The comparison part of `dev/vignettes/opakapaka.qmd` gets one sentence that points here.
* NEWS: one line. Draft in this folder, in the form of the pull request template.

**Then:** the rendered article as HTML in this folder for the project lead, my reading, Fable's review (is it useful, does it read well, is anything false), fixes, the project lead.

**Added by the project lead, 2027-01-02: an opal model on the full 100 years of data that SS3 had (1949 to 2048), to test whether the years of data explain the 4 points of the fit that are not separated.** Compared over 1949 to 2023; with and without the almost exact indices, with today's timing and with that of the middle of the year.
Also with the index SE of SS3 itself, 0.0001 (project lead, 2027-01-02): 1.093, 1.073 and 1.034 at SD 0.1, 0.02 and 0.005 had not levelled off. In steps, each from the one before.
