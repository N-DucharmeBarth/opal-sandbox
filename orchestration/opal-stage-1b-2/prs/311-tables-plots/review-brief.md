# Review of #311, part 1: the fit to the data

Orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa. Fork branch `tmp-311-data-fit`, frozen at 1f7fc37d, on 39ce5696's successor of `tmp-360-min-age` (fa4c2822 has the same content of #360): read only its own commits. Design, decisions, notes, draft, pictures: this folder. Report only; push nothing to opal.

**Most important**
1. **Statistics.** Expected values are those of the objective; the SD of a proportion and of a mean for each likelihood (multinomial, Dirichlet, Dirichlet-multinomial, with `add_to_comp`, `var_adjust`, `n_cap`, pooled and truncated tails): by hand and by simulation from the model (the 95% interval of a mean covers about 95%, the standardised residual has SD 1). Francis (2011) TA1.8 as cited. Weighting of the summed samples. The densities of the table's rows give the objective's terms back.
2. **Right place and time:** seasons, several samples in a step, samples outside the years, `use = FALSE`, weight 0, a fleet with two sets of bins, length and weight for one fleet, other units, indices with creep, extra SD, hyperstability, several q, age range, `min_age = 0`.
3. **Both engines give the same** where the rules are the same; 0.2.0's numbers and default uses did not change but where the draft says so.
4. **The plots, as an assessment scientist sees them:** 1, 3 and 25 fleets, 1 sample, a gap of years, narrow and wide, `show = "quantiles"`. Can one misread them? Are caption and help plain and true?
5. It survives what comes next: a likelihood per fleet (`prs/likelihood-per-fleet/brief.md`), averaged catchability (#444), partitions.
6. Try to break it; deliberate mistakes that no test notices; code that could be simpler.

`review.md` in this folder on your own branch `claude/opal-311-review`; findings ranked blocking, should fix, nit, each with a call that shows it; at most 20 lines to me. Keep the session for the later parts. No other agents; runs of about a minute where possible, side by side. No model names in files or commits apart from the attribution lines of your own instructions.
