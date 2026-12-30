# Gemini review of #316 (4dac4085): what was done

Every finding that could be run was run on the branch and on `dev`: **none is new in the branch**. Fixed here: those that break what the pull request promises. The rest: `issue-draft-03-setup-gaps.md`.

| Finding | Verdict | Done |
|---|---|---|
| 1 `timing$process` takes any text | right, on `dev` too; the lines are this branch's | fixed; also integer codes |
| 2 encodings outside UTF-8, other names | right, on `dev` too | issue |
| 3 NA target, version on an unversioned parameter | right, on `dev` too; theta silently 1 | issue, first item |
| 4 length-weight not positive | right, on `dev` too | issue |
| 5 four tests pass on `dev` | right | two now fail there; the unused-index and weight-theta tests stay as regression tests |
| 6 a wrong step or sex hides other gaps | right | fixed |
| 7 a mistake in `parameters` repeated for `phases` | right | fixed |
| 8 factor, Date, bad data in the format phase | right | fixed |
| 9 duplicated timing keys | right, on `dev` too | issue |
| 10 fuzz coverage | right | issue |
| 11 empty list of forms | right | fixed |
| 12 tibble calendar | right | fixed |
| 13 wording | `type` added; `origin` NA is tolerated, not promised, so the specification stays | fixed in part |

Design questions: index parameters of an unused index: a later small pull request (already noted); `origin`: left.
