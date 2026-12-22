# The first age class can be age 0 (`min_age`)

Before #298 builds age-indexed inputs.

### Problem

`min_age` is `dt` and read-only, so the first age class is one step old. Annual SS3 models recruit at age 0: the stage 1a swordfish build labels every age a year high and shifts the growth reference ages by hand; the EPO bigeye replication needed a `growth_age_offset` row and a +0.25-year shift; blue shark (Task 4) will meet it. The engine already runs it: the swordfish legacy round trip keeps `min_age = 0` with an unchanged objective.

### Scope

* `opal_config(min_age = )`: 0 or `dt` (default `dt`, today's behaviour).
* Used for age labels in tables and outputs, for `biology()`'s interpolation of vectors at age, and for the conversion of `A1`, `A2` and other ages in years.
* CONFIG-SPEC 5.2 and 5.12 state the rule once; `opal_from_legacy()` keeps writing the source's value.

### Acceptance

* A configuration with `min_age = 0` and one with `min_age = dt` and every age shifted by hand give identical engine inputs.
* The swordfish B7 build of the handover review needs no shifted ages.
* Default unchanged: every existing configuration gives identical tables.

### Dependencies

None; before #298.

### Design note

Principle 3 (ages in fishery terms); a proposed amendment to dev/DESIGN.md. No `config_format` change while the default stays `dt`.
