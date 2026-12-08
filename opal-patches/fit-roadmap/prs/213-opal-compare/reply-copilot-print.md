Agreed, reproduced: `print(cmp, digits = 3)` and `print(records, row.names = TRUE)` errored. Fixed in 054bb64: the compact defaults (`digits = 6`, `row.names = FALSE`) apply only when the caller does not supply them; positional `print(cmp, 3)` works too; tested.

---
_Drafted with [Claude Code](https://claude.ai/code)_
