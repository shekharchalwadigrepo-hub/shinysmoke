#' Example Rhino-style application runner
#'
#' Returns a path to the bundled Rhino-style example application.
#' In a real Rhino project you would typically call \code{rhino::app()}.
#'
#' @return Character path to the example application directory.
#' @export
#' @examples
#' \dontrun{
#' smoke_test(run_example_rhino_app())
#' }
run_example_rhino_app <- function() {
  system.file("example_rhino_app", package = "shinysmoke")
}
