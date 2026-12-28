pkgload::load_all("/home/user/m-rel", quiet = TRUE); i <- opaka_quickstart_inputs()
x <- opal_fit(opal_obj(i$data, i$parameters, i$map, metadata = list(stock = "Opakapaka")), newton_steps = 5L); opal_save(x, commandArgs(TRUE)[1]); cat(format(packageVersion("opal")), format(x$fit$objective, digits = 15), "\n")
