# Time of one gradient with each value, in turns so that both see the same machine.
# Rscript 07-timing.R (nothing else running)
source("common.R")
one <- function(model) {
  o <- lapply(c("renormalise", "accumulate"), function(t) {
    quiet(opal_rtmb(opal_build(opal_obj(opal_setup(with_tails(study_config(model), t), engine = "event_walk"))))) })
  n <- 15L
  t <- replicate(9L, vapply(o, function(x) {
    system.time(for (i in seq_len(n)) x$gr(x$par * (1 + 1e-10 * i)))[["elapsed"]] / n * 1000 }, 1))
  data.frame(model = model, ms_renormalise = median(t[1, ]), ms_accumulate = median(t[2, ]))
}
d <- do.call(rbind, lapply(c("opakapaka", "io_yft", "npo_swo"), one))
write.csv(d, "results/timing.csv", row.names = FALSE)
print(d, digits = 3)
