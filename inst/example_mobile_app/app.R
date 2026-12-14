library(shiny)

# Minimal shinyMobile-style example (requires shinyMobile when run for real)
# This version uses standard shiny so the package can be checked without the dependency.
# In a real project replace with f7Page / f7SingleLayout from shinyMobile.

ui <- fluidPage(
  titlePanel("shinyMobile-style Smoke Test Example"),
  sidebarLayout(
    sidebarPanel(
      sliderInput("n", "Points:", 10, 100, 40),
      actionButton("update", "Update")
    ),
    mainPanel(
      plotOutput("plot"),
      tags$p("This mimics a mobile-friendly layout for smoke testing.")
    )
  )
)

server <- function(input, output, session) {
  output$plot <- renderPlot({
    input$update
    plot(rnorm(input$n), main = "Mobile-style plot")
  })
}

shinyApp(ui, server)
