Agreed. Kept the test (it is what found the four missing globals) and declared `codetools` in `Suggests`, with `skip_if_not_installed("codetools")` at the top of the test (92a4555). `codetools` is a recommended package shipped with R and already in `renv.lock`.

---
_Drafted with [Claude Code](https://claude.ai/code)_
