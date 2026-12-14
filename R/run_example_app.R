#' Example golem-style application runner
#'
#' A minimal illustration of how packages (including those created with
#' the golem framework) typically expose their Shiny application.
#'
#' @return A \code{shiny.appobj}.
#' @export
#' @examples
#' \dontrun{
#' app <- run_example_app()
#' smoke_test(app)
#' }
run_example_app <- function() {
  app_dir <- system.file("example_app", package = "shinysmoke")
  shiny::shinyAppDir(app_dir)
}
