With `growth_model = "cessation"` and `growth_sd_model = "sd"`, the default SD reference lengths that `opal_model()` sets up are taken from the cessation curve at `A1` / `A2`, not from `log_L1` / `log_L2`. The defaults therefore do not give the CV-implied SDs the documentation describes, and `get_map()` fixes them, so the mismatch stays in the fit unless the user sets them.

Found by the Copilot review of #218 (`R/parameters.R`, around line 63).

**Proposed fix:** derive the default SD parameters from the reference lengths the cessation curve actually uses (or change the documentation, if the current behaviour is intended), with a test that the defaults reproduce the CV-implied SDs at A1 and A2.

**Numerical impact:** changes default starting/fixed values for this non-default growth combination, so fits using it with default SDs would change. Needs a NEWS entry and possibly a scientific contract note; to be decided in the PR. Check the EPO bigeye case study (cessation + SD-linear), which sets these from SS3.
