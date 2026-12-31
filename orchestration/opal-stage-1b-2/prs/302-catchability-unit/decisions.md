# Decisions for #302

**User, 2026-12-31: the default prior on the uncentred catchability keeps SD 5** (lognormal, centred on the start), final after the trial on five real models (`study/README.md`): with the full data B0 moves by at most 0.36% (0.04 SE), with SD 1.5 by up to 4%. First decided on 2026-12-22, to be tried before it is final.

ENGINE-SPEC section 8 ("#302 tests SD 5 on real models ... before it is final") and CONFIG-SPEC 5.12 get "final, 2026-12-31" with the pull request.

To be told to the user with the pull request, *(proposed)*: a stored configuration always stays `"centred"` (R41 would have converted some); the start comes from the unfished stock; the upper bound for strongly depleted stocks.
