# DESIGN.md §11 addition (to consider, not a commitment)

Carried by #296's docs PR (or the next end-of-wave DESIGN.md PR). Under §11
"Framework", after the logistic-slope question:

> - Should the stock-recruit relationship offer a parameterisation whose
>   parameters are less correlated? B0 (or R0) and steepness are strongly
>   correlated when steepness is below about 0.8, because most recruitments
>   lie below R0. Estimating mean recruitment and steepness, with B0 derived,
>   has been suggested (nmfs-ost/ss3-doc#131 discussion). A question for the
>   stock-recruit forms of stage 7 and for MCMC parametrisation (Catch, below),
>   to consider rather than a planned change.

Source: the comment thread of nmfs-ost/ss3-doc#131 (January 2023), where the
correlation and the mean-recruitment reparameterisation were raised by SS3's
developer; the a/b (slope at the origin) form was judged not to fix it.
