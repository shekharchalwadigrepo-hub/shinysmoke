# CRAN submission comments for shinysmoke 0.1.0

## Test environments

- Local: R 4.4.x on Linux (Chromium available)
- GitHub Actions: Ubuntu, Windows, macOS (see `.github/workflows/R-CMD-check.yaml`)
- win-builder: (to be filled after submission checks)
- R-hub: (to be filled after submission checks)

## R CMD check results

0 errors | 0 warnings | 0 notes

(Notes, if any, will be explained here after running on the platforms above.)

## Downstream dependencies

None.

## Additional comments

- All tests that launch a headless browser use `skip_on_cran()`. This matches the approach taken by `{shinytest2}` itself, because a Chromium browser is not guaranteed on CRAN check machines.
- Examples that require a browser are wrapped in `\dontrun{}`.
- Optional packages (`teal`, `teal.data`, `rhino`, `shinyMobile`) are in Suggests only.
- Multi-tab support (`tabs` and `tab_check_selectors` arguments) is included, with a working example app.
- Author: Shekhar Eranna Chalwadi <skrchalwadicg@gmail.com>
- Repository: https://github.com/shekharchalwadigrepo-hub/shinysmoke
