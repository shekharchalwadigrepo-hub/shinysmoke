library(shiny)

ui <- fluidPage(
  titlePanel("Multi-Tab Smoke Test Example"),
  tabsetPanel(
    id = "main_tabs",
    tabPanel(
      title = "Plot",
      value = "plot",
      sidebarLayout(
        sidebarPanel(
          sliderInput("n", "Number of points:", 10, 100, 40),
          actionButton("go", "Update Plot")
        ),
        mainPanel(
          plotOutput("plot")
        )
      )
    ),
    tabPanel(
      title = "Summary",
      value = "summary",
      h3("Summary Statistics"),
      verbatimTextOutput("summary")
    ),
    tabPanel(
      title = "Data",
      value = "data",
      h3("Sample Data"),
      tableOutput("table")
    )
  )
)

server <- function(input, output, session) {
  data <- reactive({
    input$go
    rnorm(input$n)
  })

  output$plot <- renderPlot({
    plot(data(), main = "Random Points", xlab = "Index", ylab = "Value")
  })

  output$summary <- renderPrint({
    summary(data())
  })

  output$table <- renderTable({
    data.frame(Index = seq_along(data()), Value = data())
  })
}

shinyApp(ui, server)
