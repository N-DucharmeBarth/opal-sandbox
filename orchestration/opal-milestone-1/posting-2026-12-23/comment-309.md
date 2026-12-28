From the audit of recorded follow-ups (2026-12-23), two small points for this issue:

* **Stored checks after a rule change.** #288 changed what "passes" means, but the version of stored checks stayed the same, so `opal_grid(resume = TRUE)` can mix fits judged by two rules. With contract v7: raise the version whenever a check changes, and rerun older checks.
* **The check of invalid catch** reports no problem when the catch array does not have three dimensions. With partitions it should stop instead.
