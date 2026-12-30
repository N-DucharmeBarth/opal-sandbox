# Shorten the "default prior moved" message of parameter_values()

## What this changes

`parameter_values(init = )` says when a default prior moves with the new
starting value (#379). The message was about 300 characters; in a build that
sets many starting values (34 on the swordfish replication of #320) it hides the
other messages. It is now one line:

```
parameter_values(): default prior of catchability (version 'q') moved with the new start (see ?parameter_values).
```

- The message id, class (`opal_verb_prior_moved`), and when it fires are
  unchanged.
- The `priors()` call that centres the first moved prior on its old value again
  is no longer in the text. It is on the condition, as `restore`;
  `?parameter_values` and CONFIG-SPEC section 9 say so.
- The #379 tests that ran the printed call now run `restore` and check the same
  things on it.

NEWS:

> * The message of `parameter_values()` for a default prior that moves with a new
>   starting value is one line. The `priors()` call that restores the old centre
>   is on the condition (`restore`), not in the text.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; full test suite run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JTvPMKTm4Zuyi2Fb7
