# shinysmoke

<!-- badges: start -->
[![R-CMD-check](https://github.com/shekharchalwadigrepo-hub/shinysmoke/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/shekharchalwadigrepo-hub/shinysmoke/actions/workflows/R-CMD-check.yaml)
[![CRAN status](https://www.r-pkg.org/badges/version/shinysmoke)](https://CRAN.R-project.org/package=shinysmoke)
<!-- badges: end -->

**Smoke testing for Shiny applications.**

Quickly verify that a Shiny app starts, becomes idle, and that critical UI elements are present — analogous to smoke tests for FastAPI or other web services.

## Installation

```r
install.packages("shinysmoke")
```

Or the development version:

```r
pak::pak("shekharchalwadigrepo-hub/shinysmoke")
```

## Basic usage

```r
library(shinysmoke)

# Check if a browser is available (useful before running smoke tests)
if (browser_available()) {
  smoke_test("path/to/app")
}

# Verify specific elements exist after load
smoke_test(
  "path/to/app",
  check_selectors = c("h1", "#plot", ".btn")
)
  "path/to/app",
  check_selectors = c("h1", "#plot", ".btn")
)

# Test an application function (common in packages / golem)
smoke_test(myPackage::run_app)

# Health-check an already running application
smoke_test_url("http://127.0.0.1:3838")
```

## More examples

### Slow-starting or heavy applications

```r
smoke_test(
  "path/to/heavy_app",
  timeout = 90,
  check_selectors = c("#dashboard", "#main-plot")
)
```

### Force a specific port

```r
smoke_test(
  "path/to/app",
  port = 3838,
  check_selectors = c("h2")
)
```

### Quiet mode (useful in CI logs)

```r
smoke_test("path/to/app", quiet = TRUE)
smoke_test_url("http://127.0.0.1:3838", quiet = TRUE)
```

### Pass extra AppDriver options

```r
smoke_test(
  "path/to/app",
  height = 900,
  width = 1400,
  check_selectors = c("#plot", ".navbar")
)
```

### Deployed applications

```r
# Public shinyapps.io / Posit Connect / etc.
smoke_test_url("https://my-org.shinyapps.io/my-app/")

# With a longer timeout for cold starts
smoke_test_url(
  "https://connect.example.com/my-app/",
  timeout = 45
)
```

### Integration with testthat

```r
test_that("main app passes smoke test", {
  skip_on_cran()
  app_path <- system.file("example_app", package = "shinysmoke")
  expect_no_error(
    smoke_test(
      app_path,
      check_selectors = c("h2", "#plot", "#go"),
      quiet = TRUE
    )
  )
})
```

### Using the bundled example app

```r
app_path <- system.file("example_app", package = "shinysmoke")
smoke_test(app_path, check_selectors = c("h2", "#plot", "#n", "#go"))
```

### Multi-step smoke tests

```r
# Critical user flow without a full shinytest2 test
smoke_test_steps(
  app = "path/to/app",
  steps = function(app) {
    app$set_inputs(n = 75)
    app$click("go")
    app$wait_for_idle()
  },
  check_selectors = c("#plot", "#go")
)
```

### Framework-specific examples

#### teal (clinical / pharma apps)

```r
# Requires the teal package
if (requireNamespace("teal", quietly = TRUE)) {
  app <- run_example_teal_app()
  smoke_test(app, check_selectors = c("body", ".teal-primary-col"))
}

# Typical real-world pattern
# app <- teal::init(data = ..., modules = ...)
# smoke_test(shiny::shinyApp(app$ui, app$server))
```

#### shinyMobile

```r
# Bundled mobile-style example
smoke_test(run_example_mobile_app())

# Real shinyMobile app
# smoke_test("path/to/mobile/app")
# or use f7Page-based shinyApp object
```

#### Rhino (enterprise Shiny framework)

```r
# Bundled Rhino-style example
smoke_test(run_example_rhino_app())

# Real Rhino project (project root containing app.R that calls rhino::app())
# smoke_test("path/to/rhino/project")
# or
# smoke_test(rhino::app)
```

#### Golem-style / package application functions

```r
# Packages (including golem apps) often expose a run_* function
smoke_test(myPackage::run_app)

# Or use the bundled helper
app <- run_example_app()
smoke_test(app)
```

### Modular applications

```r
# The package includes a modular example
mod_path <- system.file("example_module_app", package = "shinysmoke")
smoke_test(
  mod_path,
  check_selectors = c("#hist1-hist", "#hist1-bins", "h3")
)
```

### Keep the driver for custom follow-up

```r
driver <- smoke_test("path/to/app", stop = FALSE, check_selectors = c("#plot"))
driver$set_inputs(n = 40)
driver$click("go")
driver$wait_for_idle()
print(driver$get_value(output = "caption"))
driver$stop()
```

## Why smoke tests?

Full end-to-end and snapshot tests with `{shinytest2}` are powerful but can be slow and brittle. Smoke tests answer a simpler question: *does the application even start and serve its basic interface?*

They are ideal for:

- Continuous integration gates
- Pre-deployment checks
- Local sanity checks before running the full test suite

## Requirements

- A modern Chromium-based browser (required by `{shinytest2}` / `{chromote}`)
- The application must be able to start without interactive input

See the package vignette for more examples and recommendations.
