# Recruitment deviations at the ends of the series: find the window and treat it

After {{N1}}. The first to move out of stage 1b if the date slips.

### Problem

The first and last recruitment deviations are informed mainly by the prior. On WCPO bigeye and IO yellowfin the data curvature of a deviation is below 1 only at the ends: the last 6 and 7 quarters by a count rule (cohorts seen by 20 or fewer composition observations at selectivity above 0.1). Estimating them freely costs nothing in a penalised fit, but they are where Laplace fits lose identifiability and where MCMC repeats the prior. Today a user fixes them by step number.

### Scope

* A setup diagnostic that lists, per deviation, how many composition observations see its cohort, and names the window by the rule (a setting for the count; default from the study).
* `recruitment(cfg, window = )`: `"estimate"` (default: nothing changes), `"fix"` (window deviations fixed at 0, b = 0) or `"tie"` (tied to the nearest deviation outside the window). It writes `estimate` and `share` on the deviation rows, so a direct edit gives the same table.
* After a fit, the identifiability diagnostic of #340 Part A reports the data curvature of each deviation.

### Acceptance

* The rule reproduces the study's windows on the two bundled models.
* `"fix"` and `"tie"` equal the direct edits; bias adjustment follows {{N1}}.
* The PR compares the three treatments as refits on IO yellowfin and WCPO bigeye (B0, terminal depletion, terminal recruitment): the study fitted only "last 8 at 0".

### Dependencies

{{N1}}.

### Design note

Principle 1 (the wrapper writes rows); principle 3 (a default from the data, a message in the user's terms). Which treatment is the default is an open question for DESIGN §11.
