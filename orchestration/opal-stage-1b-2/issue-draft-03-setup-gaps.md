# opal_setup(): mistakes in directly edited tables that still pass, or end in a plain R error

Found by Gemini's review of #316 and checked by running; all of them were there before #316. They need tables edited by hand or written by a converter: the verbs do not write such rows.

**Passes, and the model is not the one asked for**

1. `target = NA` on a row of `length_comp_theta` or `weight_comp_theta`, or no row for a fleet with a Dirichlet-multinomial: the fleet gets theta = 1, fixed, without a message. **The one that matters most**: it changes the fit.
2. A second set of rows with a `version` on a parameter that has no versions, e.g. `initial_deviation`: accepted; the new engine then gets 88 values for 44 ages.
3. Two `timing` rows with the same key for an index, composition, catch or movement: the first is used. Only spawning is checked.

**Stops, but late or with a plain R error**

4. `length_weight_a` or `length_weight_b` at 0 or below: "src_edges must be monotonically increasing" with weight compositions, else a start that is not finite.
5. Fleet, index, pool or version names in another encoding (a Windows-1252 file read in a UTF-8 session): "Character encoding must be UTF-8, Latin-1 or bytes". Partition names are checked since #316. Accents in a session with the "C" locale fail in the same way.

**Said by the 0.2.0 engine only**

6. Observed bins narrower than the model's own: the fish predicted in a model bin are shared among them by width. 0.2.0 warns (without an id); the new engine does the same sharing and says nothing. Found when the messages of both engines were compared for 1,447 configurations (#301). `io_yft`'s articles have such bins.

**Proposed**

- 1 to 4: refuse with a classed error, in the phase that checks rows of that kind. No configuration that means something is lost.
- 5: the check of partition names for every name the engine sorts.
- 6: one message with an id from `opal_setup()`, the same on both engines, naming the fleets.
- The fuzz test edits `settings` and `partition_groups` too, draws wrong options and wrong column types, has a model with weight compositions, and compares the id of each targeted edit's problem.

No result changes for a sound configuration.
