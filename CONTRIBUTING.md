# Contributing to shinysmoke

Thank you for considering a contribution!

## Development setup

1. Clone the repository.
2. Install development dependencies:
   ```r
   install.packages(c("devtools", "roxygen2", "testthat", "pkgdown", "shinytest2"))
   ```
3. Make sure a Chromium-based browser is installed (required for smoke tests).

## Making changes

- Follow the existing code style.
- Add or update tests in `tests/testthat/`.
- Document new functions with roxygen2 comments.
- Run `devtools::document()` and `devtools::check()` before submitting a PR.
- Browser-dependent tests must use `skip_on_cran()` (and ideally `skip_if_not(browser_available())`).

## Pull requests

- Open an issue first for larger changes.
- Keep PRs focused.
- Update `NEWS.md` for user-facing changes.

## Code of conduct

Be kind and respectful.
