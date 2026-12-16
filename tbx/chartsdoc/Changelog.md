# Release Notes

## Version 2.3.7
* Required all CI tests to pass before packaging and releasing the toolbox
* Restored CI test coverage for MATLAB R2025a and R2025b
* Used explicit test discovery and installed Test Framework Extensions in CI
* Enabled build checks during packaging while skipping duplicate tests
* Pinned toolbox packaging to MATLAB R2026b

## Version 2.3.6
* Added a dedicated build check for package version consistency
* Updated the build to generate XML test and coverage reports
* Ensured release-tag validation runs on every package build
* Updated GitHub Actions checkout to the latest major version

## Version 2.3.5
* Improvements to the `GettingStarted.m` file

## Version 2.3.4
* Restored build-only dependencies for demo compatibility

## Version 2.3.3
* Cleaned up the charts' H1 lines so that `>> help Chart_Examples` is more informative
* Removed build-only dependencies; will restore when this is a product feature
* Updated the `buildfile` to use the `DocMakerTask`

## Version 2.3.2

* Updated `matlab.toml` to include release compatibility

## Version 2.3.1

* Updated UUID to fix FX issue

## Version 2.3.0

* Upgrade to use TOML-based projects in R2026b
* Generate documentation using DocMaker
* Remove app and Java dependencies
* Refactor code to make all charts self-contained

## Version 2.2.6

* Added `Interactions` property to the `WaterfallChart` and updated the examples

## Version 2.2.5

* Updated the build file to include tests

## Version 2.2.4

* Added the `WaterfallChart`

## Version 2.2.3

* Removed the apps packaging project (`.prj`) and associated resources
* Set `AutoResizeChildren` to `"off"` in all App Container figures

## Version 2.2.2

* Fixed `ls` vs. `dir` bug (affected non-Windows platforms)

## Version 2.2.1

* Fixed typo in README

## Version 2.2.0

* Converted live script examples to new plain text format
* Updated app and added new documentation
* Added several new chart examples

## Version 2.1.2

* Added the `SankeyChart`

## Version 2.1.1

* Minor fixes for compatibility with MATLAB release R2022a

## Version 2.1

* Initial release on GitHub (previously available on File Exchange only)
