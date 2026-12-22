Two corrections from the stage 1b specification (#296).

* **Cost.** The issue text gives about 0.06 s per ADREPORTed value. Measured on IO yellowfin, `sdreport()` costs a fixed 10 to 17 s for a second tape plus about 2 ms per value.
* **`vulnerable_biomass` for a fleet** has no defined time in stage 1b (a fleet can have catch and compositions at different times in a step), so it stays a stage message. For an index it is evaluated at the observation time.
