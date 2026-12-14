library(testthat)
library(shinysmoke)

test_that("browser_available returns a logical", {
  expect_type(browser_available(), "logical")
  expect_length(browser_available(), 1L)
})

test_that("smoke_test rejects invalid arguments", {
  expect_error(smoke_test(NULL, timeout = -1))
  expect_error(smoke_test("dummy", check_selectors = 123))
  expect_error(smoke_test("dummy", timeout = 0))
})

test_that("smoke_test_url validates inputs", {
  expect_error(smoke_test_url(""))
  expect_error(smoke_test_url("http://example.com", timeout = 0))
  expect_error(smoke_test_url(NULL))
})

test_that("example application passes smoke test", {
  skip_on_cran()
  skip_if_not(browser_available())
  skip_if_not_installed("shinytest2")

  result <- smoke_test(
    app = run_example_app(),
    check_selectors = c("h2", "#plot", "#go", "#n"),
    quiet = TRUE,
    timeout = 45,
    report = FALSE
  )
  expect_s3_class(result, "shinysmoke_result")
  expect_equal(result$status, "passed")
})

test_that("modular example passes smoke test", {
  skip_on_cran()
  skip_if_not(browser_available())
  skip_if_not_installed("shinytest2")

  app_path <- system.file("example_module_app", package = "shinysmoke")
  result <- smoke_test(
    app = app_path,
    check_selectors = c("h3", "#hist1-bins"),
    quiet = TRUE,
    timeout = 45,
    report = FALSE
  )
  expect_equal(result$status, "passed")
})
