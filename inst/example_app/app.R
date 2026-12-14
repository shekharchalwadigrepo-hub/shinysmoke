library(shiny)

ui <- fluidPage(
  titlePanel("shinysmoke Example Application"),
  sidebarLayout(
    sidebarPanel(
      sliderInput(
        inputId = "n",
        label = "Number of points:",
        min = 10,
        max = 100,
        value = 50
      ),
      actionButton(inputId = "go", label = "Update")
    ),
    mainPanel(
      plotOutput(outputId = "plot"),
      textOutput(outputId = "caption")
    )
  )
)

server <- function(input, output, session) {
  output$caption <- renderText({
    paste("Showing", input$n, "points")
  })

  output$plot <- renderPlot({
    set.seed(1)
    plot(rnorm(input$n), rnorm(input$n), main = "Random points")
  })
}

shinyApp(ui = ui, server = server)
