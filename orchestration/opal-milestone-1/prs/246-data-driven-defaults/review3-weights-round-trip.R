# Review 3 of #246: S2 round trips of weights() by hand.
suppressPackageStartupMessages(pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE))
src <- readLines(file.path(Sys.getenv("OPAL_DIR"), "tests/testthat/test-config-biology.R"))
eval(parse(text = src[1:47]))
cols <- c("parameter","target","group","init","lower","upper","estimate","phase","prior","prior_par1","prior_par2","origin")
show <- function(lbl, cfg) { r <- rows_of(cfg, "length_comp_theta"); cat(lbl, ":\n"); print(r[intersect(cols, names(r))], row.names = FALSE) }
w <- function(cfg, d) suppressMessages(weights(cfg, "length_composition", distribution = d))
for (preset in c("default", "legacy")) {
  for (bio in c(FALSE, TRUE)) {
    cat("\n#### preset", preset, "biology", bio, "\n")
    cfg <- if (bio) config_quiet(preset = preset, biology = bio_inputs()) else config_quiet(preset = preset)
    show("opal_config()", cfg)
    mn <- w(cfg, "multinomial")
    show("-> multinomial", mn)
    back <- w(mn, "dirichlet_multinomial")
    show("-> multinomial -> DM", back)
    r0 <- rows_of(cfg, "length_comp_theta"); r1 <- rows_of(back, "length_comp_theta")
    cc <- setdiff(names(r0), "origin")
    if (nrow(r0)) cat("identical except origin:", identical(`row.names<-`(r0[cc], NULL), `row.names<-`(r1[cc], NULL)), "\n")
    # Likelihood row too.
    l0 <- cfg$likelihood[cfg$likelihood$component == "length_composition", ]
    l1 <- back$likelihood[back$likelihood$component == "length_composition", ]
    lc <- setdiff(names(l0), "origin")
    cat("likelihood rows identical except origin:", identical(`row.names<-`(l0[lc], NULL), `row.names<-`(l1[lc], NULL)), "\n")
    show("-> multinomial -> dirichlet -> DM", w(w(mn, "dirichlet"), "dirichlet_multinomial"))
    show("-> DM -> dirichlet (row kept)", w(cfg, "dirichlet"))
  }
}
