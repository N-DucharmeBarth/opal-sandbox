# Walk-through for the merge of 301-followups, opal 450 (head 91d7a850)

- **What:** five fixes of points that Copilot found in `dev`: edited MCMC draws are refused; a posterior summary made with other outputs is refused, with the call that makes it again; objects of an incompatible opal cannot be used for posterior summaries; a fleet or output that the user called `rdev_y` keeps its name; a finished grid can be read from a read-only folder.
- **Why:** each could give a wrong or old number, or stop, without a word.
- **Not:** no model result changes.
- **Checked:** reviewer (all five right, no changes needed), 55,618 checks.
- **Could go wrong:** a script that edits stored draws and attaches them again stops; a stored posterior summary of the new engine has to be made again once.
- **Docs:** help, CONFIG-SPEC (two messages), NEWS.
- Closes nothing; part of #301.
