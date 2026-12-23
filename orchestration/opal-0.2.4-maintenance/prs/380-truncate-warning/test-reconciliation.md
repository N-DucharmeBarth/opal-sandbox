# Specification tests of #380

18 tests, written from the brief without the code. Against the implementation (bc3ee6be): 17 pass; 1 failed, because the brief said that an import of a prepared list cannot be checked. It can: `lf_obs_in` / `wf_obs_in` keep the proportions from before the pooling. The brief was wrong, not the code; the test now expects the warning (fleet_1, 25%, by hand 5 of 20). No bug found by these tests.
