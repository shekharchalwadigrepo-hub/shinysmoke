library(shiny)

# Simple module
histogramUI <- function(id) {
  ns <- NS(id)
  tagList(
    sliderInput(ns("bins"), "Number of bins:", min = 5, max = 50, value = 20),
    plotOutput(ns("hist"))
  )
}

histogramServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    output$hist <- renderPlot({
      x <- faithful$waiting
      bins <- seq(min(x), max(x), length.out = input$bins + 1)
      hist(x, breaks = bins, col = "steelblue", border = "white",
           main = "Old Faithful waiting times")
    })
  })
}

ui <- fluidPage(
  titlePanel("Modular Smoke Test Example"),
  sidebarLayout(
    sidebarPanel(
      histogramUI("hist1")
    ),
    mainPanel(
      h3("This app demonstrates a Shiny module"),
      p("The histogram on the left is created by a module.")
    )
  )
)

server <- function(input, output, session) {
  histogramServer("hist1")
}

shinyApp(ui, server)
