#' Example teal application runner
#'
#' Returns a path to the bundled teal example application.
#' Requires the \pkg{teal} and \pkg{teal.data} packages to be installed.
#'
#' @return Character path to the example application directory.
#' @export
#' @examples
#' \dontrun{
#' if (requireNamespace("teal", quietly = TRUE) &&
#'     requireNamespace("teal.data", quietly = TRUE)) {
#'   smoke_test(run_example_teal_app())
#' }
#' }
run_example_teal_app <- function() {
  system.file("example_teal_app", package = "shinysmoke")
}
