# Memory of the phased-estimation article's R process, chunk by chunk (#267).
lines <- readLines("phased.R")
starts <- grep("^## ----", lines)
chunks <- split(lines, cumsum(seq_along(lines) %in% starts))
st <- function() { s <- readLines("/proc/self/status"); 
  v <- function(k) as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", grep(paste0("^", k, ":"), s, value = TRUE))) / 1024^2
  sprintf("RSS %.2f GB, peak RSS %.2f GB, VM %.2f GB", v("VmRSS"), v("VmHWM"), v("VmSize")) }
for (ch in chunks) {
  lab <- sub("#\\| label: ", "", grep("#\\| label:", ch, value = TRUE)[1])
  t0 <- proc.time()[[3]]
  r <- tryCatch({ eval(parse(text = ch), envir = globalenv()); "ok" }, error = function(e) conditionMessage(e))
  cat(sprintf("%-18s %-8s %6.1fs  %s  cache %d runtimes\n", lab, substr(r, 1, 60), proc.time()[[3]] - t0, st(),
              length(ls(opal:::.opal_obj_cache))))
  if (identical(lab, "random")) break
}
gc(); cat("after gc:", st(), "\n")
