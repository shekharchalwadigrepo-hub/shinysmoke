# shinysmoke 0.1.0

* Initial CRAN release.
* `smoke_test()` and `smoke_test_steps()` for lightweight smoke testing of Shiny applications.
* Automatic self-contained HTML screenshot reports (`report = TRUE` by default).
* Multi-tab support via `tabs` and `tab_check_selectors` arguments (clicks tabs, verifies content, captures screenshots of each tab).
* Example runners for plain Shiny, modules, multi-tab, golem-style, teal, Rhino-style, and shinyMobile-style apps.
* `browser_available()` helper.
* GitHub Actions CI/CD workflows for R-CMD-check (with Chrome) and pkgdown.
