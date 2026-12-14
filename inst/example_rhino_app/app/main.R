# In a real Rhino app this would be a box module exporting ui() and server().
# Kept here only for illustration of the expected structure.

# box::use(
#   shiny[bootstrapPage, textInput, actionButton, textOutput, NS, moduleServer]
# )
#
# #' @export
# ui <- function(id) {
#   ns <- NS(id)
#   bootstrapPage(
#     textInput(ns("name"), "Name"),
#     actionButton(ns("go"), "Go"),
#     textOutput(ns("out"))
#   )
# }
#
# #' @export
# server <- function(id) {
#   moduleServer(id, function(input, output, session) {
#     output$out <- renderText(paste("Hello", input$name))
#   })
# }
