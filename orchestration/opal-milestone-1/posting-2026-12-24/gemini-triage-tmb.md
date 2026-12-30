# Triage of Gemini's review of the TMB issue (2026-12-25 UTC)

* M1 (second example, wrong cause; its "right" value is itself far from exact): confirmed here (one observation of the same two-mode model does not stop early, 1.547192). The example is removed; one sentence says that an unforced case was seen.
* M2, M3 (claims on the edge of the support; end points of `range` in the warning): accepted; the guarded warning tried here in a copy: it warns in the example at 7, not without a failure, and changes no residual. The binomial and gamma claims are gone; one careful sentence stays.
* S1 (RTMB, versions): accepted; versions 1.9.27 and 3.0 are Gemini's run. S2 (180 models): removed. S3: accepted. Nits: NaN in the title, `call. = FALSE`; the platform is left out because the underflow example is gone.
* For opal: RTMB takes `oneStepPredict()` when it is built: a repair in TMB reaches users only with a new RTMB. TMB 1.9.27 and RTMB 3.0 are on CRAN; opal's lock file has 1.9.25 and 2.0.
