# Walk-through for the merge of 360-min-age (head 349fe0c7)

- **What:** models can start at age 0; the default fecundity follows growth and weight; the CV of length stays constant outside the reference ages (default preset).
- **Why:** Stock Synthesis starts at age 0; stale fecundity was a silent error; a straight line could make the SD negative.
- **Not:** age 0 needs the new engine; the default stays one step; imports keep their results; the legacy preset keeps the straight line.
- **Checked:** three looks of a reviewer, two reviews of Gemini (the last: ten points, all fixed), 54,881 checks, blue shark against the 25 SDs of Stock Synthesis.
- **Could go wrong:** default-preset models with ages outside the reference ages change slightly (blue shark B0 -0.15% if it followed the rule); code that reads the default fecundity from the table gets NA; old imports with K multipliers and min_age other than 1 have to be made again; some models with lengths below 0 stop now.
- **Docs:** help, both specifications, NEWS; no vignette.
- **Closes** #360 and #435.
