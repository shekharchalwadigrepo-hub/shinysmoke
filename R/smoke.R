#' Smoke test a Shiny application
#'
#' Starts a Shiny application in a headless browser, waits for it to become
#' idle, and optionally verifies that specific CSS selectors exist in the
#' page. When \code{report = TRUE} (the default), a self-contained HTML report
#' with screenshots is generated.
#'
#' @param app Path to a Shiny application directory, a function that returns
#'   a \code{shiny.appobj}, a \code{shiny.appobj} itself, or a URL to a
#'   running application.
#' @param timeout Maximum number of seconds to wait for the application to
#'   load and become idle. Default is 30.
#' @param check_selectors Optional character vector of CSS selectors that
#'   must be present in the DOM after the application becomes idle.
#' @param port Optional port number. Use \code{0} for a random port.
#' @param quiet Logical. If \code{TRUE}, suppress informational messages.
#' @param stop Logical. If \code{TRUE} (default), stop the application after
#'   the test.
#' @param report Logical. If \code{TRUE} (default), generate an HTML report
#'   containing screenshots.
#' @param report_file Optional path for the HTML report. Defaults to a
#'   timestamped file in \code{tempdir()}.
#' @param tabs Optional character vector of CSS selectors that identify
#'   tab links or buttons (e.g. \code{c(".nav-link[data-value='tab1']", "#tab2")}).
#'   When provided, the test will click each tab in order, wait for the app
#'   to become idle, capture a screenshot, and (if supplied) verify selectors
#'   that are only visible on that tab. Useful for multi-tab applications.
#' @param tab_check_selectors Optional named list of character vectors.
#'   Names should match the tab selectors (or be positional). Each element
#'   is a vector of CSS selectors that must exist after that tab is activated.
#' @param ... Additional arguments passed to
#'   \code{\link[shinytest2]{AppDriver}$new()}.
#'
#' @return A list of class \code{shinysmoke_result} with elements:
#'   \describe{
#'     \item{app}{The \code{AppDriver} object (already stopped if \code{stop = TRUE}).}
#'     \item{report}{Character path to the HTML report, or \code{NULL}.}
#'     \item{status}{Character: \code{"passed"} or \code{"failed"}.}
#'   }
#'
#' @export
#' @examples
#' \dontrun{
#' # Basic smoke test
#' result <- smoke_test(run_example_app())
#'
#' # Multi-tab smoke test with screenshots of every tab
#' result <- smoke_test(
#'   "path/to/multi_tab_app",
#'   tabs = c(".nav-link[data-value='plot']", ".nav-link[data-value='summary']"),
#'   tab_check_selectors = list(
#'     ".nav-link[data-value='plot']" = c("#plot"),
#'     ".nav-link[data-value='summary']" = c("#summary_table")
#'   )
#' )
#' browseURL(result$report)
#' }
smoke_test <- function(
    app,
    timeout = 30,
    check_selectors = NULL,
    port = 0,
    quiet = FALSE,
    stop = TRUE,
    report = TRUE,
    report_file = NULL,
    tabs = NULL,
    tab_check_selectors = NULL,
    ...
) {
  rlang::check_installed("shinytest2", reason = "to run smoke tests")

  if (!is.numeric(timeout) || length(timeout) != 1L || timeout <= 0) {
    stop("`timeout` must be a positive number.", call. = FALSE)
  }
  if (!is.null(check_selectors) && !is.character(check_selectors)) {
    stop("`check_selectors` must be a character vector or NULL.", call. = FALSE)
  }
  if (!is.logical(stop) || length(stop) != 1L) {
    stop("`stop` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!is.logical(report) || length(report) != 1L) {
    stop("`report` must be TRUE or FALSE.", call. = FALSE)
  }

  if (!is.null(tabs) && !is.character(tabs)) {
    stop("`tabs` must be a character vector of CSS selectors or NULL.", call. = FALSE)
  }
  if (!is.null(tab_check_selectors) && !is.list(tab_check_selectors)) {
    stop("`tab_check_selectors` must be a named list or NULL.", call. = FALSE)
  }

  if (!quiet) {
    cli::cli_h1("Running Shiny smoke test")
  }

  shiny_args <- list()
  if (!is.null(port) && is.numeric(port) && port != 0) {
    shiny_args$port <- as.integer(port)
  }

  app_driver <- tryCatch(
    shinytest2::AppDriver$new(
      app_dir = app,
      load_timeout = timeout * 1000L,
      timeout = timeout * 1000L,
      wait = TRUE,
      shiny_args = shiny_args,
      ...
    ),
    error = function(e) {
      if (!quiet) {
        cli::cli_alert_danger("Failed to start Shiny application: {conditionMessage(e)}")
      }
      stop(
        "Smoke test failed while starting the application: ",
        conditionMessage(e),
        call. = FALSE
      )
    }
  )

  if (isTRUE(stop)) {
    on.exit(try(app_driver$stop(), silent = TRUE), add = TRUE)
  }

  screenshots <- list()
  status <- "passed"
  fail_message <- NULL

  if (isTRUE(report)) {
    shot <- .capture_screenshot(app_driver, "after_load")
    if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
  }

  if (!quiet) {
    cli::cli_alert_success("Application started and became idle")
  }

  # Multi-tab support
  if (!is.null(tabs) && length(tabs) > 0) {
    if (!quiet) {
      cli::cli_alert_info("Switching through {length(tabs)} tab(s)")
    }
    for (i in seq_along(tabs)) {
      tab_sel <- tabs[[i]]
      tab_label <- paste0("tab_", i, "_", gsub("[^A-Za-z0-9]", "_", tab_sel))

      if (!quiet) {
        cli::cli_alert_info("Activating tab: {tab_sel}")
      }

      clicked <- tryCatch(
        {
          # Prefer native click; fall back to JS click if the element
          # is not recognised as a standard Shiny input
          app_driver$click(selector = tab_sel)
          TRUE
        },
        error = function(e) {
          # Fallback: direct JavaScript click
          tryCatch({
            js <- sprintf("document.querySelector('%s').click()", gsub("'", "\\\\'", tab_sel, fixed = TRUE))
            app_driver$run_js(js)
            TRUE
          }, error = function(e2) FALSE)
        }
      )

      if (clicked) {
        app_driver$wait_for_idle(timeout = timeout * 1000L)
      } else {
        if (!quiet) {
          cli::cli_alert_danger("Failed to click tab '{tab_sel}'")
        }
      }

      if (isTRUE(report)) {
        shot <- .capture_screenshot(app_driver, tab_label)
        if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
      }

      # Per-tab selector checks
      tab_sels <- NULL
      if (!is.null(tab_check_selectors)) {
        if (!is.null(names(tab_check_selectors)) && tab_sel %in% names(tab_check_selectors)) {
          tab_sels <- tab_check_selectors[[tab_sel]]
        } else if (i <= length(tab_check_selectors)) {
          tab_sels <- tab_check_selectors[[i]]
        }
      }

      if (!is.null(tab_sels) && length(tab_sels) > 0) {
        for (sel in tab_sels) {
          sel_js <- gsub("'", "\\\\'", sel, fixed = TRUE)
          js_code <- sprintf("document.querySelector('%s') !== null", sel_js)
          exists <- tryCatch(app_driver$get_js(js_code), error = function(e) FALSE)
          if (!isTRUE(exists)) {
            status <- "failed"
            fail_message <- paste0("On tab '", tab_sel, "', missing selector '", sel, "'")
            if (isTRUE(report)) {
              shot <- .capture_screenshot(app_driver, paste0("failure_", tab_label))
              if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
            }
            if (!quiet) {
              cli::cli_alert_danger(fail_message)
            }
            break
          }
          if (!quiet) {
            cli::cli_alert_success("Found on tab: {sel}")
          }
        }
        if (status == "failed") break
      }
    }
  }

  # Global selector checks (run on the final tab or initial view)
  if (status == "passed" && !is.null(check_selectors) && length(check_selectors) > 0) {
    if (!quiet) {
      cli::cli_alert_info("Checking {length(check_selectors)} CSS selector(s)")
    }
    for (sel in check_selectors) {
      sel_js <- gsub("'", "\\\\'", sel, fixed = TRUE)
      js_code <- sprintf("document.querySelector('%s') !== null", sel_js)
      exists <- tryCatch(app_driver$get_js(js_code), error = function(e) FALSE)

      if (!isTRUE(exists)) {
        status <- "failed"
        fail_message <- paste0("Missing element matching selector '", sel, "'")
        if (isTRUE(report)) {
          shot <- .capture_screenshot(app_driver, "failure")
          if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
        }
        if (!quiet) {
          cli::cli_alert_danger("Selector not found: {sel}")
        }
        # Generate report before stopping
        report_path <- if (isTRUE(report)) {
          tryCatch(
            .generate_html_report(screenshots, status, fail_message, report_file),
            error = function(e) NULL
          )
        } else {
          NULL
        }
        if (!is.null(report_path) && !quiet) {
          cli::cli_alert_info("HTML report written to: {.path {report_path}}")
        }
        stop(fail_message, call. = FALSE)
      }
      if (!quiet) {
        cli::cli_alert_success("Found: {sel}")
      }
    }
  }

  # Success path
  report_path <- NULL
  if (isTRUE(report)) {
    report_path <- tryCatch(
      .generate_html_report(screenshots, status, fail_message, report_file),
      error = function(e) NULL
    )
    if (!is.null(report_path) && !quiet) {
      cli::cli_alert_info("HTML report written to: {.path {report_path}}")
    }
  }

  if (!quiet) {
    cli::cli_alert_success("Smoke test passed")
  }

  out <- list(
    app = app_driver,
    report = report_path,
    status = status
  )
  class(out) <- c("shinysmoke_result", "list")
  invisible(out)
}


#' Multi-step smoke test for a Shiny application
#'
#' Starts a Shiny application and then executes a user-supplied function
#' that can perform a short sequence of interactions.
#'
#' @param app Same as in \code{\link{smoke_test}}.
#' @param steps A function that receives the \code{AppDriver} object.
#' @param timeout Same as in \code{\link{smoke_test}}.
#' @param check_selectors Same as in \code{\link{smoke_test}}.
#' @param quiet Same as in \code{\link{smoke_test}}.
#' @param report Logical. Generate an HTML report with screenshots.
#' @param report_file Optional path for the HTML report.
#' @param ... Additional arguments passed to \code{\link{smoke_test}}.
#'
#' @return A list of class \code{shinysmoke_result} (see \code{\link{smoke_test}}).
#' @export
#' @examples
#' \dontrun{
#' result <- smoke_test_steps(
#'   app = run_example_app(),
#'   steps = function(app) {
#'     app$set_inputs(n = 75)
#'     app$click("go")
#'     app$wait_for_idle()
#'   }
#' )
#' result$report
#' }
smoke_test_steps <- function(
    app,
    steps,
    timeout = 30,
    check_selectors = NULL,
    quiet = FALSE,
    report = TRUE,
    report_file = NULL,
    ...
) {
  if (!is.function(steps)) {
    stop("`steps` must be a function.", call. = FALSE)
  }

  # Start without generating the initial report; we handle it here
  res <- smoke_test(
    app = app,
    timeout = timeout,
    check_selectors = check_selectors,
    quiet = quiet,
    stop = FALSE,
    report = FALSE,
    ...
  )
  app_driver <- res$app

  on.exit(try(app_driver$stop(), silent = TRUE), add = TRUE)

  screenshots <- list()
  status <- "passed"
  fail_message <- NULL

  if (isTRUE(report)) {
    shot <- .capture_screenshot(app_driver, "after_load")
    if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
  }

  if (!quiet) {
    cli::cli_alert_info("Executing smoke-test steps")
  }

  tryCatch(
    steps(app_driver),
    error = function(e) {
      status <<- "failed"
      fail_message <<- conditionMessage(e)
      if (isTRUE(report)) {
        shot <- .capture_screenshot(app_driver, "failure")
        if (!is.null(shot)) screenshots <<- c(screenshots, list(shot))
      }
      if (!quiet) {
        cli::cli_alert_danger("Steps failed: {conditionMessage(e)}")
      }
      # Generate report then rethrow
      if (isTRUE(report)) {
        rp <- tryCatch(
          .generate_html_report(screenshots, status, fail_message, report_file),
          error = function(err) NULL
        )
        if (!is.null(rp) && !quiet) {
          cli::cli_alert_info("HTML report written to: {.path {rp}}")
        }
      }
      stop(e)
    }
  )

  if (isTRUE(report) && status == "passed") {
    shot <- .capture_screenshot(app_driver, "after_steps")
    if (!is.null(shot)) screenshots <- c(screenshots, list(shot))
  }

  report_path <- NULL
  if (isTRUE(report)) {
    report_path <- tryCatch(
      .generate_html_report(screenshots, status, fail_message, report_file),
      error = function(e) NULL
    )
    if (!is.null(report_path) && !quiet) {
      cli::cli_alert_info("HTML report written to: {.path {report_path}}")
    }
  }

  if (!quiet && status == "passed") {
    cli::cli_alert_success("Multi-step smoke test passed")
  }

  out <- list(
    app = app_driver,
    report = report_path,
    status = status
  )
  class(out) <- c("shinysmoke_result", "list")
  invisible(out)
}


#' Health-check a running Shiny application by URL
#'
#' @param url Full URL of the Shiny application.
#' @param timeout Maximum seconds to wait for a response.
#' @param expected_status Expected HTTP status code.
#' @param quiet Logical. Suppress messages if \code{TRUE}.
#'
#' @return \code{TRUE} invisibly on success.
#' @export
#' @examples
#' \dontrun{
#' smoke_test_url("http://127.0.0.1:3838")
#' }
smoke_test_url <- function(
    url,
    timeout = 15,
    expected_status = 200L,
    quiet = FALSE
) {
  rlang::check_installed("httr2", reason = "to perform URL smoke tests")

  if (!is.character(url) || length(url) != 1L || !nzchar(url)) {
    stop("`url` must be a single non-empty character string.", call. = FALSE)
  }
  if (!is.numeric(timeout) || timeout <= 0) {
    stop("`timeout` must be a positive number.", call. = FALSE)
  }

  if (!quiet) {
    cli::cli_alert_info("Checking URL: {url}")
  }

  resp <- tryCatch(
    httr2::request(url) |>
      httr2::req_timeout(timeout) |>
      httr2::req_perform(),
    error = function(e) {
      if (!quiet) {
        cli::cli_alert_danger("Request failed: {conditionMessage(e)}")
      }
      stop("Smoke test failed for URL '", url, "': ", conditionMessage(e), call. = FALSE)
    }
  )

  status <- httr2::resp_status(resp)
  if (status != expected_status) {
    stop(
      "Expected HTTP status ", expected_status, " but received ", status,
      " from ", url,
      call. = FALSE
    )
  }

  if (!quiet) {
    cli::cli_alert_success("URL responded with status {status}")
  }
  invisible(TRUE)
}
