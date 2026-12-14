#' Example shinyMobile-style application runner
#'
#' Returns a path to the bundled mobile-style example.
#'
#' @return Character path to the example application directory.
#' @export
#' @examples
#' \dontrun{
#' smoke_test(run_example_mobile_app())
#' }
run_example_mobile_app <- function() {
  system.file("example_mobile_app", package = "shinysmoke")
}
