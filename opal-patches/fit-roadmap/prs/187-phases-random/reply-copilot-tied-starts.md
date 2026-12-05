Agreed, reproduced and fixed in f206f36. RTMB starts a map level shared by random-effect entries at the mean of their starts (`rdev_y = c(0.2, 0.6)` tied gives 0.4 on the full tape), while the earlier phases held 0.2 and 0.6. Tied random-effect entries are now held at their level's mean; entries fixed by the map keep their own values. The new test checks the held values are `c(0.4, 0.4)` and that phase 1 equals the fixed-effect fit with them fixed at 0.4; it fails on 14745d7.

---
_Drafted with [Claude Code](https://claude.ai/code)_
