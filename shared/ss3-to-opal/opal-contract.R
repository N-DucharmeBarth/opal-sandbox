# Nicholas Ducharme-Barth
# 2026/12/09
# Check that a stored opal fit was made under the model contract of the opal
# the case studies are built with, with a clear message when it was not.
#
# Copyright (c) 2026 Nicholas Ducharme-Barth
# GPL-3.0

#_____________________________________________________________________________
#' The model contract of the opal the case studies are built with
#'
#' opal 0.2.0 (02a0ad2) writes \code{opal_model_contract_v6}; fits stored under
#' an earlier contract (v5: opal <= 0.1.2) cannot be read and must be refitted.
opal_contract_expected = "opal_model_contract_v6"

#_____________________________________________________________________________
#' Check the model contract of a stored fit
#'
#' Call on the result of \code{opal::opal_read()}. Errors with a refit
#' instruction when the fit's \code{x$model$scientific_version} is missing or
#' differs from \code{expected}.
#'
#' @param x a fit (or opal object) read with \code{opal::opal_read()}.
#' @param path \code{character}; the file it came from, named in the message.
#' @param expected \code{character}; the contract the fit must carry.
#' @param refit \code{character}; what to do about it, named in the message.
#' @param strict \code{logical}; error rather than return \code{FALSE}.
#' @return \code{TRUE} (invisibly) when the contract matches; otherwise an
#'   error or, with \code{strict = FALSE}, \code{FALSE} with a warning.
check_opal_contract = function(x, path = NULL, expected = opal_contract_expected,
                               refit = "Refit it with the case study's refit switch (see its scripts/ and README).",
                               strict = TRUE) {
    found = tryCatch(x$model$scientific_version, error = function(e) NULL)
    if (is.character(found) && length(found) == 1L && !is.na(found) && identical(found, expected)) {
        return(invisible(TRUE))
    }
    found_txt = if (is.character(found) && length(found) == 1L && !is.na(found)) found else "no contract recorded"
    msg = sprintf("%s was stored under %s, but opal %s writes %s. %s",
        if (is.null(path)) "The stored fit" else sprintf("The stored fit '%s'", path),
        found_txt, "0.2.0 (02a0ad2)", expected, refit)
    if (strict) stop(msg, call. = FALSE)
    warning(msg, call. = FALSE)
    invisible(FALSE)
}
