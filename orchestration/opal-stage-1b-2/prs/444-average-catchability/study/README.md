# Study of averaging over catchability (#444)

* `01-simulation.R <scenario> <first> <last>`: small model, four forms, results in `results/<scenario>-*.csv`; `run-all.sh` runs all.
* `02-real-model.R <model> <form>`: a real model with random recruitment deviations, one form in each run (first the form `start`); results in `results/real-*.csv`.
* `03-summary.R`: the tables of the simulations, `results/summary.txt`.

`OPAL_SRC` is a checkout of the branch. Run on 0f435566; later commits change messages' tests and texts only. Timings of Opakapaka with nothing else running; those of the simulations with three runs at a time.
