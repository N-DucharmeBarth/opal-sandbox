# ISC SHARKWG working paper: status

Brief: `README.md`. Branch `claude/isc-sharkwg-wp-orchestrator`.

## Log
* 2026-12-11: brief and example report (user upload, minus an unrelated Oracle download document) added by the opal milestone 1 orchestrator; orchestrator session being started.
* 2026-12-11: orchestrator session_01DnfY2J1kHTZUK7qQm6UNBq started; read brief, ORCHESTRATION.md, devlog, example report. Note: the npo-bsh case study bridges the 2022 assessment (S6_base, SS3 3.30.19), not a 2023 base case. Plan and open questions sent to the user; waiting for answers before starting the writer.
* 2026-12-11: user answers recorded in README; outcome documents in sources/ (SC22 outcomes + summary report, SSSC01 outcomes, FAC20). Writer W1 started (Opus).
* 2026-12-11: W1 early message, defaults accepted (no reply needed): 3 figures from npo-bsh caches (bridge S6->B2e; O0 vs B2e; fits SSB/B0, O2 omitted) via scripts/04-isc-sharkwg-wp-figures.r; paper assets/isc-sharkwg-wp-2027.qmd + assets/isc-sharkwg-wp-2027/ (partials, csl, bib, docx, static); page assets/isc-sharkwg-2027.qmd like sc22.qmd; navbar "ISC docs" > "SHARKWG 2027 data prep"; home card 5 with bsh photo. #258 described as open unless merged before 12-18. Quotes: SC22 outcomes para 16, SSSC01 outcomes para 23, FAC20 para 40; work plan cited to DESIGN.md.
* 2026-12-11: user: only PR is opal-documentation; no sandbox PR into main. Figure script moved into the opal-documentation branch (assets/isc-sharkwg-wp-2027/scripts/); sandbox branches (this one, writer/reviewer hand-off files) are working branches, never merged. Sent to W1.
* 2026-12-11: user: no devlog entry for this job (explicit permission to skip).
* 2026-12-11: user: add Phil and Darcy as co-authors (Philipp Neubauer, Darcy Webber per opal DESCRIPTION). Sent to W1 with default order and provisional affiliations (Dragonfly Data Science; Quantifish); order and affiliations asked of the user.
* 2026-12-11: user: author order Ducharme-Barth, Neubauer, Webber, Carvalho; provisional affiliations accepted as final. Sent to W1.
* 2026-12-12: W1 final: branch ready (3a5ad5d). Open questions for the user (ask with the PR command): the three requests in "For the working group"; citing the public opal-sandbox repo; CI warning (page renders before paper, iframe not inlined; harmless). #258 described as "in review". Para numbering of SC22/SSSC01 sent to the reviewer to verify. Reviewer W2 started.
* 2026-12-12: review received; quotes, funders, cache numbers, format and site verified clean. Fixes (B1, S1-S5, nits) sent to W1 as fixer. Asked the user about the "For the working group" requests and the opal-sandbox citation (pending).
* 2026-12-12: user: "For the working group" reframed: notify, respect SHARKWG autonomy; invite feedback on important features and on evaluation/validation criteria for opal to be considered a candidate for management advice in 2027; drop the three requests. opal-sandbox citation kept (public repo; user did not object). Sent to W1. (User is lead opal developer and lead SHARKWG assessment modeller.)
* 2026-12-12: W1 fix round done: PR head 18372f4 (on upstream main 415c163; checked: B1, S1, abstract, WG section), tmp 3d0ddf1 render ok (run 48903878598), notes c32f2e2. Page renamed assets/sharkwg-2027.qmd. Open for the user: (a) tension between the work-plan sentence "for software evaluation, not intended to inform management advice" (lines 49, 176, cited to DESIGN.md) and the invitation on criteria for a candidate for management advice in 2027; (b) title-page footnote "author's permission" with four authors.
* 2026-12-12: user: footnote -> "authors' permission". Management advice: case studies are software evaluation only; the parallel 2027 opal model has the potential end goal of management advice, decided by SHARKWG (evaluates alongside SS3, may put forward to ISC plenary), then ISC plenary, then WCPFC SC23. Sent to W1 (last text round).
* 2026-12-12: final text round 9c7b900 checked (management-advice statements match DESIGN.md "Status of outputs" and the sandbox README; footnote plural). Writer archived. PR command sent to the user. Possible follow-up for the user: DESIGN.md "Status of outputs" still says the blue shark comparison is not intended to inform advice.
* 2026-12-12: user opened the PR. Round 2 (user): add index fits and length-composition fits (SS3 B2e vs O1-mid) and selectivity by fleet (new O2-mid fit: O2 setup with mid-year lengths; fallback cached O2 labelled not converged). O0 stays for the conversion figure. Worker W3 started.
* 2026-12-12: W3 early message: SS3 B2e Report/CompReport committed (no rerun). W3 could not get push to the fork (add_repo denied); orchestrator attached the fork with push (clone /home/user/opal-documentation) and will git am W3's format-patch series from claude/isc-sharkwg-wp-writer onto 9c7b900, push, and run the render check. Defaults accepted: 6 figures (index, comps aggregated per fleet, selectivity at length for estimated fleets).
* 2026-12-12: W3 final: O1-mid refit identical to cache; O2-mid not converged (max grad 1.45, Hessian not PD, 8 pars at bounds; 9 starts 1416.253-1416.314) so fig-selex shows cached O2 labelled not converged. 6 figures, PDF 19 pages. Orchestrator applied the patch (tree matched), viewed the three new PNGs, pushed 6e3ee48, pushed tmp-isc-sharkwg-wp 680c401 (head + render workflow, force), started reviewer W4, archived W3.
* 2026-12-12: W4 review: reruns byte-identical, SS3 numbers match. S1: applying SS3 length selectivity within age to O1-mid catch-at-age (post hoc) brings comp SD ratios 1.18-2.07 -> 0.83-1.06. Orchestrator decisions: S1 (a) add check + text + gap-table row + opal issue draft; S2 exclude zero-catch fleet-years (F3 1993-2000) from comp aggregation; S3-S5 and nits as suggested. Fixer W5 started (patch route).
* 2026-12-12: W5 fixes applied (S1 check in script 05 + wp-fits-lensel-check.csv: SD ratio 0.84-1.07 with within-age length selectivity; S2 10 no-catch fleet-years excluded; S3-S5; nits). Orchestrator corrected the new gap row: DESIGN.md 8.2 lists "Age-based and combined age and length selectivity" with stage 5 (two-component design, 5.5), so "Not a roadmap item" was wrong; now "With stage 5 (...); not listed as a blue shark requirement". Issue draft issue-draft-opal-length-selectivity-within-age.md on claude/isc-sharkwg-wp-writer.
* 2026-12-17: user request: polish prose (no "--" in prose, no sentence-initial "Because", no bold paragraph openers, smoother "State of development and roadmap", rewrite the "nothing in this paper presumes" sentence). Fable worker W6 started from 200db9a: plan first, then revise; patch route; orchestrator applies and pushes.
* 2026-12-17: user: "--" is fine for ranges; remove only dash use in prose. Sent to W6 (already mid-edit; check its patch keeps range "--").

## Plan
Sections (example structure): unnumbered Abstract; 1 Introduction (purpose, 2027 SS3 assessment, opal in brief, support and funding); 2 Methods (opal's state: 0.2.0, milestone 1, roadmap stages; bridging approach S6 -> B2e -> opal O0-O2); 3 Results (bridge, how far opal reproduces B2e, simplifications); 4 Discussion (gaps, plan to the April 2027 assessment meeting, what is shown there, what the WG decides); unnumbered Acknowledgements, References, Figures.

Workers (max two):
* W1 writer (Opus): opal-documentation fork branch from upstream main, qmd + assets copied from the example, render check on a tmp-* fork branch, notes.md and pr-draft.md under prs/<branch>/.
* W2 pre-PR reviewer (Opus, factual bar): every claim against code, records, outcome texts; report only.

| Item | State |
| --- | --- |
| User answers | received 2026-12-11 (README "Answers") |
| W1 writer | done, archived; final PR head 9c7b900 (fork isc-sharkwg-wp-2027, 5 commits on upstream main 415c163); notes/pr-draft on claude/isc-sharkwg-wp-writer @ 219dce9 |
| W2 review | done, archived; review.md on claude/isc-sharkwg-wp-review @ 475b30e; all blocking/should-fix fixed (checked by orchestrator) |
| PR | open; user pushed d21115d ("2nd pass") and 200db9a ("small edits") on 86dfb40, 2026-12-17; polish round in progress |
| W6 prose polish | running: session_01DnfY2HN2Q8mjryoWaaNCgs (Fable), polish-plan.md + patches-polish on claude/isc-sharkwg-wp-writer |
| W3 fits/selectivity figures | done, archived; 1 patch on claude/isc-sharkwg-wp-writer @ 546510c |
| W4 review of round 2 | done, archived: 0 blocking, 5 should-fix, 7 nits; review-round-2.md on claude/isc-sharkwg-wp-review @ 48bf48c |
| W5 round 2 fixes | done, archived; patch on claude/isc-sharkwg-wp-writer @ bf6e4a5 (tree a24de6d matched) |
