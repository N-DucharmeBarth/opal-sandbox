### joint tape and gradient (each against the same dynamics with catch = pope)

| model | dynamics | form | tape lines | vs pope | joint gradient s | vs pope | load |
|---|---|---|---|---|---|---|---|
| opaka | walk | pope | 75,401 | +0.0 % | 0.0010 | +0 % | 0.87-0.88 |
| opaka | walk | pope_cap_full | 111,703 | +48.1 % | 0.0020 | +100 % | 0.89-0.90 |
| opaka | walk | pope_cap_survivors | 94,938 | +25.9 % | 0.0010 | +0 % | 0.92-0.92 |
| opaka | walk | pope_cap_softmin | 108,403 | +43.8 % | 0.0010 | +0 % | 0.93-0.93 |
| opaka | walk | pope_cap_scalar | 82,753 | +9.8 % | 0.0010 | +0 % | 0.96-0.96 |
| opaka | lean | pope | 57,474 | +0.0 % | 0.0010 | +0 % | 0.88-0.89 |
| opaka | lean | pope_cap_full | 90,476 | +57.4 % | 0.0020 | +100 % | 0.90-0.91 |
| opaka | lean | pope_cap_survivors | 77,011 | +34.0 % | 0.0010 | +0 % | 0.92-0.92 |
| opaka | lean | pope_cap_softmin | 87,176 | +51.7 % | 0.0020 | +100 % | 0.93-0.94 |
| opaka | lean | pope_cap_scalar | 58,493 | +1.8 % | 0.0010 | +0 % | 0.97-0.97 |
| ioyft | walk | pope | 954,475 | +0.0 % | 0.0130 | +0 % | 0.96-0.98 |
| ioyft | walk | pope_cap_full | 1,208,800 | +26.6 % | 0.0160 | +23 % | 0.99-0.99 |
| ioyft | walk | pope_cap_survivors | 997,416 | +4.5 % | 0.0140 | +8 % | 1.00-1.00 |
| ioyft | walk | pope_cap_softmin | 1,201,456 | +25.9 % | 0.0140 | +8 % | 1.00-1.00 |
| ioyft | walk | pope_cap_scalar | 1,065,754 | +11.7 % | 0.0140 | +8 % | 0.97-1.01 |
| ioyft | lean | pope | 496,756 | +0.0 % | 0.0100 | +0 % | 0.98-0.98 |
| ioyft | lean | pope_cap_full | 589,527 | +18.7 % | 0.0110 | +10 % | 0.99-1.00 |
| ioyft | lean | pope_cap_survivors | 539,597 | +8.6 % | 0.0090 | -10 % | 1.00-1.00 |
| ioyft | lean | pope_cap_softmin | 582,354 | +17.2 % | 0.0110 | +10 % | 1.00-1.00 |
| ioyft | lean | pope_cap_scalar | 509,845 | +2.6 % | 0.0100 | +0 % | 1.00-1.03 |
| wcpo | walk | pope | 3,703,938 | +0.0 % | 0.0450 | +0 % | 1.00-1.00 |
| wcpo | walk | pope_cap_full | 4,023,552 | +8.6 % | 0.0500 | +11 % | 0.96-0.99 |
| wcpo | walk | pope_cap_survivors | 3,767,251 | +1.7 % | 0.0460 | +2 % | 0.99-1.00 |
| wcpo | walk | pope_cap_softmin | 4,012,694 | +8.3 % | 0.0500 | +11 % | 1.04-1.01 |
| wcpo | walk | pope_cap_scalar | 3,834,249 | +3.5 % | 0.0430 | -4 % | 1.03-1.00 |
| wcpo | lean | pope | 2,405,649 | +0.0 % | 0.0310 | +0 % | 1.00-0.96 |
| wcpo | lean | pope_cap_full | 2,561,094 | +6.5 % | 0.0350 | +13 % | 0.99-0.99 |
| wcpo | lean | pope_cap_survivors | 2,469,920 | +2.7 % | 0.0340 | +10 % | 1.08-1.04 |
| wcpo | lean | pope_cap_softmin | 2,548,829 | +6.0 % | 0.0330 | +6 % | 1.01-1.01 |
| wcpo | lean | pope_cap_scalar | 2,417,209 | +0.5 % | 0.0330 | +6 % | 1.00-1.00 |

### exactness against the same options with catch = pope

| form | dynamics | model | objective identical | gradient identical | objective rel. diff | gradient rel. diff (max) |
|---|---|---|---|---|---|---|
| pope_cap_full | lean | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_full | lean | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_full | lean | wcpo | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_full | walk | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_full | walk | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_full | walk | wcpo | TRUE | FALSE | 0.0e+00 | 2.5e-15 |
| pope_cap_scalar | lean | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_scalar | lean | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_scalar | lean | wcpo | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_scalar | walk | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_scalar | walk | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_scalar | walk | wcpo | TRUE | FALSE | 0.0e+00 | 3.1e-15 |
| pope_cap_softmin | lean | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_softmin | lean | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_softmin | lean | wcpo | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_softmin | walk | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_softmin | walk | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_softmin | walk | wcpo | TRUE | FALSE | 0.0e+00 | 6.2e-16 |
| pope_cap_survivors | lean | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_survivors | lean | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_survivors | lean | wcpo | TRUE | FALSE | 0.0e+00 | 4.8e-17 |
| pope_cap_survivors | walk | opaka | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_survivors | walk | ioyft | TRUE | TRUE | 0.0e+00 | 0.0e+00 |
| pope_cap_survivors | walk | wcpo | TRUE | FALSE | 0.0e+00 | 7.7e-16 |

### Laplace (deviations random, sigma_R free, compression on)

| model | label | joint tape | Laplace objective | objective call s | gradient s | inner Hessian s | load |
|---|---|---|---|---|---|---|---|
| ioyft | off | 954,475 | 14866.538970 | 13.6 | 18.1 | 3.38 | 0.60-1.03 |
| ioyft | lean-pope | 496,756 | 14866.538970 | 5.2 | 10.2 | 1.32 | 1.03-1.00 |
| ioyft | lean-pope_cap_scalar | 509,845 | 14866.538970 | 5.9 | 11.2 | 1.33 | 1.00-1.24 |
| ioyft | lean-pope_cap_survivors | 539,597 | 14866.538970 | 6.1 | 12.5 | 1.52 | 1.22-1.04 |
| ioyft | lean-pope_cap_softmin | 582,354 | 14866.538970 | 7.0 | 13.7 | 2.15 | 1.04-1.11 |
| ioyft | lean-pope_cap_full | 589,527 | 14866.538970 | 10.3 | 16.5 | 2.40 | 1.10-1.01 |
| ioyft | lean-baranov4 | 1,165,493 | 14864.011749 | 32.0 | 36.8 | 8.34 | 1.01-1.00 |
| ioyft | walk-pope | 954,475 | 14866.538970 | 12.8 | 16.9 | 2.83 | 1.00-1.00 |
| wcpo | lean-pope | 2,405,649 | 4029.144263 | 32.6 | 64.0 | 7.60 | 1.00-1.00 |
| wcpo | lean-pope_cap_scalar | 2,417,209 | 4029.144263 | 34.5 | 64.8 | 8.45 | 1.00-1.01 |
