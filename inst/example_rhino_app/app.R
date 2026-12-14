# Minimal Rhino-style example (does not require the rhino package)
# In a real Rhino project this file would contain only: rhino::app()

library(shiny)

ui <- fluidPage(
  titlePanel("Rhino-style Smoke Test Example"),
  sidebarLayout(
    sidebarPanel(
      textInput("name", "Your name:", value = "Rhino"),
      actionButton("greet", "Greet")
    ),
    mainPanel(
      textOutput("greeting"),
      tags$p("This structure mimics a Rhino application layout.")
    )
  )
)

server <- function(input, output, session) {
  output$greeting <- renderText({
    req(input$greet)
    paste("Hello", input$name, "from a Rhino-style app!")
  })
}

shinyApp(ui, server)
