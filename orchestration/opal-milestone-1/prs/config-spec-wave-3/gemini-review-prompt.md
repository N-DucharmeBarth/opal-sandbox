You are an independent reviewer for opal, an R package for age-structured fisheries stock assessment built on RTMB. Review one documentation-only pull request, PR 376: branch config-spec-wave-3 of N-DucharmeBarth/opal, opened against N-DucharmeBarth-NOAA/opal `dev`. It changes one file, dev/CONFIG-SPEC.md, the specification of the user interface (69 lines). The question is: is every statement in it true, and does it agree with the code and the other two specifications? Report only: do not change, push or comment on anything on GitHub.

Setup (Git Bash on Windows; use R 4.6.2 if you run R):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-376 && cd opal-review-376
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork config-spec-wave-3 296-engine-spec 357-raw-inputs-osa-include 359-bias-adjustment
  git checkout -b review-376 a12da3fa045bd91e4790bc8f239a978b52a2699d
  git diff origin/dev...HEAD                                             # the change
  git show fork/296-engine-spec:dev/ENGINE-SPEC.md > ../ENGINE-SPEC.md   # specification of the next engine, PR 375, not merged
Read the diff, then the whole of the CONFIG-SPEC sections it touches (5.12a, 9, 10, Appendix A), dev/DESIGN.md sections 2 and 5 to 11, and ../ENGINE-SPEC.md. Read the PR description only after you have written your own findings.

How to read it:
- The file describes the interface as it is on `dev`, and says so where something is decided but not built. A statement that sounds as if it works today, but does not, is a finding. So is a statement that something is missing when it is there.
- "Default" and "legacy" are two presets. "0.2.x", "this version" and "the new engine (stage 1b)" are different things. State which one each side of a conflict refers to.
- The entries under "Decided changes for the new engine" are decisions of the project lead. Do not argue against them on taste. Do report one that DESIGN.md or ENGINE-SPEC.md states differently, that leaves out a condition that matters, or that names the wrong issue.
- PRs 372 (branch 357-raw-inputs-osa-include) and 374 (branch 359-bias-adjustment) are open and change the same file. Report any statement that becomes wrong when they merge.

Check:
1. The table "Conditions of fitting, checking and plotting", row by row against R/: the id, the kind (error, warning, message), the function that raises it, and when. Trigger each one in R if you can. Check the sentence above the table: which conditions carry the class opal_<id> and which carry `opal_condition`. Then search R/ for ids that are raised after setup and are missing here.
2. Selectivity names (5.12a): what summary() of a configuration, fit outputs and input show and accept today for `selectivity_age`, including mirrors, shared versions and the double normal and double Richards forms.
3. The double normal joiners (section 10, item 9): recompute the largest difference between an age-based curve with ages in quarters and in years. Is 0.0016 right over reasonable parameter values, and is it true that length-based curves are not affected in practice, also when lengths are in mm or cm?
4. Every entry of "Decided changes for the new engine" against DESIGN.md section 9 and the rules (R numbers) of ENGINE-SPEC.md. Are the statistical statements right: one prior per shared value, the constant on the predictions only, the bias adjustment of 1 for deviations that are integrated out or sampled, the comparison for a sample without catch? Is the statement about Stock Synthesis (it adds `addtocomp` to the data as well) right? Check it in the Stock Synthesis source or manual.
5. Appendix A: do the sdreport and MCMC rows agree with the rest of the document, DESIGN.md and ENGINE-SPEC.md?
6. The rest of CONFIG-SPEC.md: does any older text contradict the new text? Search the whole file for each topic (rounding, add_to_comp, catch penalty, harvest-rate cap, deviation map, bias adjustment, q prior, bounds, l50, A50).
7. Section numbers, cross-references, issue numbers and stage numbers.
8. Borrowed equations, methods or ideas without a source.
These are examples, not a checklist.

Before you report a finding, search all three documents for text that resolves it, and drop it if you find such text. Quote both sides exactly, with file and line. Do not report wording preferences or formatting. Fewer, checked findings are worth more than many.

Output: one markdown report. A verdict (ready to merge, yes or no). Findings ranked blocking (a false statement, or a conflict that would lead someone to build the wrong thing) / should-fix / nit. Each: an ID, file and line, the quote or quotes, the evidence, whether it is verified (you ran or read the code) or plausible, and replacement text. Then design questions for the project lead, one plain sentence each. End with what you checked and found right.
