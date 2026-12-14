#' Example multi-tab application runner
#'
#' Returns a path to the bundled multi-tab example application.
#' Useful for demonstrating the \code{tabs} argument of \code{\link{smoke_test}}.
#'
#' @return Character path to the example application directory.
#' @export
#' @examples
#' \dontrun{
#' # Smoke test that visits every tab and captures screenshots
#' result <- smoke_test(
#'   run_example_tabs_app(),
#'   tabs = c(
#'     "a[data-value='plot']",
#'     "a[data-value='summary']",
#'     "a[data-value='data']"
#'   ),
#'   tab_check_selectors = list(
#'     "a[data-value='plot']"    = c("#plot", "#go"),
#'     "a[data-value='summary']" = c("#summary"),
#'     "a[data-value='data']"    = c("table")
#'   )
#' )
#' browseURL(result$report)
#' }
run_example_tabs_app <- function() {
  system.file("example_tabs_app", package = "shinysmoke")
}
