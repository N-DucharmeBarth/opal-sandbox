# Add design document dev/DESIGN.md

## Summary

Adds `dev/DESIGN.md`, a living design document: goals and scope, drivers
from the case studies, target architecture, invariants, the
forward-compatibility checklist, roadmap, decisions and open questions.
`CONTRIBUTING.md` and `.github/copilot-instructions.md` link to it, and the
Copilot instructions ask agents to check changes against sections 2, 6 and 7
and to report conflicts as non-blocking design questions.

## Files

* `dev/DESIGN.md` (new)
* `.github/CONTRIBUTING.md`: link in the intro and in "Coding agents"
* `.github/copilot-instructions.md`: pointer, reading-order entry, and two
  guidance bullets (forward compatibility; usability and readability)
* `.Rbuildignore`: `^dev/DESIGN\.md$`

## Numerical impact

None.

## NEWS

None (developer documentation, excluded from the build).
