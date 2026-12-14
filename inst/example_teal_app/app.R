# Minimal teal example for smoke testing
# Requires: teal, teal.data

library(shiny)
library(teal)
library(teal.data)

# Create data object (teal_data lives in teal.data)
data <- teal.data::teal_data(iris = iris)

# Use the built-in example module
mods <- teal::modules(
  teal::example_module(label = "Iris Example")
)

app <- teal::init(
  data = data,
  modules = mods
)

# Return a shiny app object
shinyApp(ui = app$ui, server = app$server)
