# #337 step (a): selectivity spec addendum, worker brief (wave 3 orchestrator, 2026-12-18)

Issue: upstream #337; the text is in `../../issue-draft-29-selectivity-natural-units.md`. Read it first: it lists the eight questions the addendum must answer. This step is the specification only. Step (b), the implementation, starts after the user approves it.

Base: upstream `dev` 64258db or later.
* Fork branch: `337-selectivity-spec`, holding the spec commit only.
* Sandbox branch: `claude/opal-milestone-1-337-selectivity-spec`.

Read:
* DESIGN §2 (principle 3, units in fishery terms; engine readability), §5-7 and §7's checklist;
* CONFIG-SPEC §5.12 (units and engine scales), the selectivity rows of §5.4-5.9, the default-starts paragraph (the data-derived starts), the default priors paragraph, §9 messages;
* `R/opal-forms.R` (the form registry), the selectivity functions in the engine (`sel_logistic()`, `sel_double_normal()`, `sel_double_richards()` and how `len_mid` is scaled), and `init_from()`.

PRs 341 (#336) and 342 (#342) are open and in fix rounds. Touch only CONFIG-SPEC (a new subsection plus the cross-references it needs). No R code.

## The user's rule on priors
Priors are evaluated on the estimation scale, in the same units as the estimated parameter, so no Jacobian adjustment is needed. This is already CONFIG-SPEC's rule for every other family. The addendum says how a user writes a selectivity prior in natural units (the centre converted exactly), how the spread is given or mapped onto the estimation scale, and the default prior per slot. The current default is normal SD 2 on the real-line slot, centred on the data-derived start, and the IO yellowfin fit is sensitive to that centre. The addendum takes a position on it.

## Deliverables
1. A CONFIG-SPEC subsection, "Selectivity parameters by name and in natural units". For each form it gives a table: slot index, name, natural unit (or "transformed scale" when none makes sense, with the reason), the transform to the engine slot including the `len_mid` scaling, bounds, default start, and default prior. Plus answers to the issue's questions 1-8: names, units, transforms, bounds, priors, `init_from()` conversion, the contract bump and handling of stored v6 objects, and the DESIGN §2/6/7 check. Name any stage 5 forms only as "declare their own names, units and transforms in the registry".
2. A worked example per form with real numbers. A short R script, `prs/337-selectivity-natural-units/spec-check.R` on the sandbox branch, round-trips every slot on the io_yft length grid and on a non-uniform or different grid: natural, then engine, then natural. It compares with the engine's selectivity curve, e.g. the peak of a double normal lands at the stated cm. It reports the maximum error. This checks the spec; it is not package code.
3. A list of every place in the package that reads or writes selectivity slot values (verbs, defaults, priors, setup, adapter, init_from, printing, plots, the article). Step (b) uses it for sizing.
4. Open questions for the user, at most about five, each with a recommendation.

## Rules
* Send a short early outline: the proposed names and units per form, and your position on priors and widths. Then wait for my answer before writing the full text.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background.
* Push the fork branch until the spec review; after that, fixes go to `tmp-*` branches. Force-pushes may be blocked in your session; if so, tell me.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
