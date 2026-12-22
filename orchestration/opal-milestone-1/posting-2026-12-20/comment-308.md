# comment on #308

Decided 2026-12-20. Reword the mapping: `dt = 1` with catch pulses and season-dated observations at `(s - 1) / n_season`, annual ageing and recruitment, start-of-year biology. `dt = 1 / n_season` would turn a four-season model with annual ages into a quarterly-age model. Setup lifts `stage_catch_timing` and `stage_observation_timing` for equal-season fractions, so verb-built seasonal models run too.
