# isc-sharkwg-wp-2027: prose polish plan (W6)

Base: fork `N-DucharmeBarth/opal-documentation`, branch
`isc-sharkwg-wp-2027` at `200db9a` (the user's "2nd pass" and "small edits"
are the baseline wording). File: `assets/isc-sharkwg-wp-2027.qmd`; line
numbers below are at `200db9a`. Nothing else in the branch is edited.

Constraints kept: every fact, number, citation and cross-reference
unchanged; tone factual; management-advice framing (case studies are
software evaluation only; the role of the parallel model is the SHARKWG's
decision) and the invitation for working-group feedback kept; format of the
example report kept (no new heading levels; the example has no `###`).
The paper at `200db9a` contains no quotation from the outcome documents
and no mention of the ISC Plenary or SC23, so none is added or edited.

## 1. Dashes as punctuation (`---`, spaced `--`)

| Line | Where | Now | Rewrite |
|---|---|---|---|
| 35 | Abstract | "Given that opal is advancing rapidly---following version 0.2.0 ..., ... is getting underway---early discussion ... offers a timely opportunity ..." | Two sentences. "opal is advancing rapidly" moves into a sentence with a colon and the three items (0.2.1 and 0.2.2 published since 0.2.0; Stage 1a nearly complete ahead of its February 2027 milestone; Stage 1b getting underway); the next sentence starts "Early discussion with the ISC Shark Working Group (SHARKWG) therefore offers ...". |
| 49 | Overview | "decide what role, if any, it should play---whether serving purely as ... or being considered as ..." | Colon: "it should play: a side-by-side diagnostic and benchmarking comparison only, or a candidate model for informing management advice." |
| 53 | Support | "shark stocks---MULTIFAN-CL and Stock Synthesis---are approaching" | Commas around the apposition. |
| 55 | Support | "in-kind scientific contributions---including core developer time from NOAA Fisheries---together with" | Commas. |
| 63 | Roadmap | "nearly complete on the development branch---with only final vignette and benchmark wrap-up remaining---and Stage 1b, which ..." | Two sentences (see section 4). |
| 160 | Timeline | "is wrapping up in December 2026---roughly two months ahead of its late-February milestone---implementation of Stage 1b ..." | Commas, and the colon-plus-"because" construction becomes two sentences: "... has improved the schedule outlook. Stage 1a (...) is wrapping up in December 2026, roughly two months ahead of its late-February milestone, so implementation of Stage 1b (...) is beginning earlier than originally assumed in the design roadmap." |
| 162, 163 | Timeline bullets | "December 2026 -- January 2027", "February -- early April 2027" | "December 2026 to January 2027", "February to early April 2027". |
| 172 | Role | "alongside SS3, or---if the model reproduces key dynamics well and satisfies the group's standards---consider whether" | Commas. |
| 175 | Role bullet | "at the April 2027 meeting---both for benchmarking ..." | Comma. |

Ranges. Kept as en dashes (numeric ranges, as instructed): years and ages
in prose and captions (1971--2020, 0--24, 1976--1993, 1994--2020,
1990--1995, 1990--1991, 1993--2000), stage numbers (Stages 5--7, 1a--4),
and everything in the tables. Two non-numeric or inconsistent ones in
running prose are changed to "to":

* line 116 "B2a--B2d" (model labels) becomes "B2a to B2d", as the
  `fig-alt` of the bridge figure already writes "B1 to B2d";
* line 132 "0.84--1.07 times" becomes "0.84 to 1.07 times", matching
  "0.88 to 1.09" and "1.18 to 2.07" in the same paragraph.

If the user wants no `--` at all in the source, the remaining ranges can be
changed to "to" mechanically; that is not done here.

## 2. Sentences starting with "Because"

| Line | Now | Rewrite |
|---|---|---|
| 53 | "Because this software transition will affect ..., the ... (WCPFC) initiated Project 123 ..." | "This software transition will affect stock assessments across regional fisheries bodies over the coming years, and in response the ... (WCPFC) initiated Project 123 ..." |
| 86 | "Because S6 is sex-structured and opal 0.2.0 models a single sex, the bridge was conducted in two parts." | "S6 is sex-structured and opal 0.2.0 models a single sex, so the bridge was conducted in two parts." |
| 110 | "Because O1's estimated stock scale hits its upper bound ..., data-fit comparisons ... use O1-mid." | "Data-fit comparisons between SS3 B2e and opal use O1-mid, since O1's estimated stock scale hits its upper bound when compositions are evaluated at start-of-year lengths." |
| 124 | "Because blue shark recruits settle in month 7 ..., start-of-year lengths ... are markedly smaller ..., biasing scale upward ..." | "Blue shark recruits settle in month 7 in the SS3 configuration, so start-of-year lengths at young ages are markedly smaller than the mid-year lengths SS3 uses ..., which biases scale upward when ..." |
| 132 | "Because this adjustment was applied post hoc ..., its effect ... remains to be tested once implemented natively in Stage 5." | "This adjustment was applied post hoc rather than inside the objective function; its effect on joint parameter estimation and stock scale remains to be tested once it is implemented natively in Stage 5." |
| 156 | "Because opal conditions directly on observed catch, it does not need a penalty ...; however, in B2e ..." | "Conditioning directly on observed catch, opal does not need a penalty on fishing mortality to stabilize optimization. In B2e, however, the removal of that penalty shifted stock scale noticeably because ..." |

Line 160's clause-initial "because" after a colon goes with its dash
rewrite above. Mid-sentence "because" (lines 35, 156) stays.

## 3. Bold openers

All become plain text; no `###` subheadings are introduced (they would add
numbered third-level entries to the table of contents, which the example
report does not have).

| Line | Now | Rewrite |
|---|---|---|
| 61, 63, 65 | "**Baseline and recent releases.**", "**Active refactoring (Stages 1a and 1b).**", "**Roadmap and open tracking.**" | Dropped; each paragraph gets a plain topic sentence (section 4). |
| 88 | "**Stepwise simplification within SS3.** Starting from S6, ..." | "The first part was a stepwise simplification within SS3. Starting from S6, ..." |
| 102 | "**Conversion to opal and diagnostic runs.** Model B2e was converted ..." | "The second part was the conversion to opal and a set of diagnostic runs. Model B2e was converted ..." |
| 104-108 | Bullets opening "**O0**", "**O1**", "**O1-noLF**", "**O1-mid**", "**O2**" | Same bullets, model names unbolded. |
| 110 | "(**O2-mid**)" inline | "(O2-mid)". |
| 162-164 | Bullets opening with bold date ranges | Same bullets, dates unbolded, followed by a colon. |
| 174-175 | Bullets opening "**Priority model features:**", "**Evaluation criteria and diagnostics:**" | The lead-in becomes "... the authors welcome the working group's views on two questions, the first about priority model features and the second about evaluation criteria and diagnostics:" and each bullet is the question alone. |

Line 45's "**o**pen **p**opulation **a**ssessment **l**ibrary" marks the
letters of the acronym, is not an opener and stays.

## 4. "State of development and roadmap" (lines 59-82)

What reads awkwardly now: the first paragraph is one block that covers the
0.2.0 feature list and the later releases; the third opens with where to
follow the project, then returns to the April schedule, then to
multi-region work, so the schedule is split from the stages it belongs to;
the stage table is referred to in the second paragraph but the reader
reaches it only after the tracking links.

Proposed order (five short paragraphs, then the table, all content kept):

1. **The version used here.** Opens with the user's "Development of opal
   is progressing rapidly" and says that the section therefore records the
   version used and what is planned. Then what 0.2.0 does, as now, with
   the long capabilities sentence split in two (model structure; likelihoods
   and tooling).
2. **Releases since.** 0.2.1 and 0.2.2 with dates and what they improved;
   model calculations unchanged, so the 0.2.0 bridging results remain
   current. Transition in: "Since the bridging runs were completed, ...".
3. **What 0.2.0 cannot yet do, and the staged plan.** The three structural
   limitations; "To remove these constraints cleanly, development is
   organized into the sequential stages summarized in @tbl-stages"; Stage
   1a (Milestone 1) and what it separates.
4. **Where the stages stand and the April target.** Stage 1a nearly
   complete by mid-December; Stage 1b scoped and getting underway; then,
   joined to it, the 2027 work plan sentence (timing, fishing-mortality and
   sex-partition stages frozen in a versioned release before the meeting in
   the last week of April 2027) and the sentence on multi-region structure
   following after April.
5. **Where to follow progress.** Design document, project board,
   newsletter (links unchanged), closing the text before the table.

Table `@tbl-stages` unchanged, still last in the section.

## 5. The decision sentence (line 49)

Now: "That decision rests entirely with the SHARKWG at the April 2027
meeting, and nothing in this paper presumes a particular outcome."

The disclaimer invites the reading it denies, and "entirely" pushes the
same way. Saying who decides and on what basis does the job without it.

* A (minimal): "That decision belongs to the SHARKWG and will be made at
  the April 2027 meeting."
* B (who decides, and how; **chosen**): "The SHARKWG will make that
  decision at the April 2027 meeting, judging the model against the
  evaluation criteria it considers appropriate; this paper invites the
  working group's views on those criteria (@sec-discussion)."
* C (fold into the previous sentence, no separate statement): "... the
  working group will have the opportunity to review it alongside SS3 at
  the April 2027 assessment meeting and to decide for itself what role, if
  any, it should play: ..."

B is chosen: it replaces the disclaimer with the mechanism (the working
group's own criteria) and points to the invitation in the Discussion, which
already asks for evaluation criteria. It adds no claim not already in the
Discussion (line 172, "satisfies the group's standards"; line 175).

For the same reason "entirely" is dropped in the two parallel places:
abstract (line 35) "rests entirely with the SHARKWG" becomes "rests with
the SHARKWG"; line 172 "is entirely up to the SHARKWG" becomes "it is for the
SHARKWG to decide how the parallel opal model is used".

## 6. Other flow edits (modest)

* Line 61 (now paragraph 1 of the roadmap section): the 60-word
  capabilities sentence is split, as in section 4.
* Line 160: "The sequence leading into the assessment workshop is:" keeps
  its wording.
* Line 166: one long sentence split at "so features not needed ...": "...
  remains an ambitious timeline. Features not needed for North Pacific
  blue shark (such as multi-area movement) are therefore deferred until
  after April."
* No change to Results numbers, tables, captions, `fig-alt` text,
  Acknowledgements, the AI-use statement, YAML or the bibliography.

Not changed, for the user to decide: the site page `assets/sharkwg-2027.qmd`
has an em dash in its title ("... 2027 — Yokohama, Japan"); it is outside
the paper.

## 7. Verification

* `grep` on the paper: no `---` outside the YAML fences, no spaced `--`,
  no Unicode em or en dash, no sentence-initial "Because", no `**` except
  line 45's acronym letters.
* Citations, cross-references, numbers: the sorted lists of `@keys`,
  `@sec-/@tbl-/@fig-` references and numeric tokens are compared between
  `200db9a` and the result.
* Render pdf, docx and html locally with the sandbox's Quarto install.
* `git diff --word-diff 200db9a HEAD` read in full for meaning changes.
