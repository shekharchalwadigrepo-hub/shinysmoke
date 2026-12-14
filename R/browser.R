#' Check whether a Chromium-based browser is available
#'
#' Returns \code{TRUE} if a browser usable by \pkg{shinytest2} / \pkg{chromote}
#' can be found. Useful for deciding whether to skip smoke tests.
#'
#' @return Logical. \code{TRUE} if a suitable browser is detected.
#' @export
#' @examples
#' browser_available()
browser_available <- function() {
  if (!requireNamespace("chromote", quietly = TRUE)) {
    return(FALSE)
  }
  tryCatch(
    {
      !is.null(chromote::find_chrome())
    },
    error = function(e) FALSE
  )
}
