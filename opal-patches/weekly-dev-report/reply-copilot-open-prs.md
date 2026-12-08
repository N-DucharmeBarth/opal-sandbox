Agreed, thanks. Fixed in 41aa97a: the quiet-week shortcut now also requires `all_open_prs` to be empty, so in-flight PRs stay listed (titles and links) in a week with no new activity. `test_quiet_week_still_lists_older_open_prs` covers both cases (open PRs listed; the "No new commits..." line only when there are none) and fails without the fix.

---
_Drafted with [Claude Code](https://claude.ai/code)_
