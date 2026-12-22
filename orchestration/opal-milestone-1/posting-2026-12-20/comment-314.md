# comment on #314

Take the marginal Hessian from the Schur complement of the joint Hessian with the two-gradient correction for variance parameters (#340 Part A, fast standard errors), with finite differences as fallback and check. A finite-difference Hessian is about twice the number of fixed effects in Laplace gradients per step: 106 on IO yellowfin, at 14-36 s each.
