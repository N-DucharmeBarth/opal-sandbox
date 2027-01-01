# Walk-through for the merge of 301-parameter-names (head 0464cfb6)

- **What:** `opal_profile()`, `opal_phases()`, `opal_jitter()` on the new engine take and show readable names by default, internal ones with `names = "internal"`; `opal_parameter_names()` and its help page map one to the other.
- **Why:** decided by the user on 2026-12-31.
- **Not:** no result changes; today's engine keeps its names; what `opal_phases()` returns is still a list with internal names.
- **Checked:** reviewer twice, Gemini (11 points, all fixed), 55,471 checks; meanings of the selectivity parameters compared with the curves.
- **Could go wrong:** scripts for the new engine with internal names stop, with the way out in the message.
- **Docs:** help of the three functions, a new help page, both specifications, NEWS.
- Closes nothing; part of #301. Open after 441.
