
<!-- README.md is generated from README.Rmd. Please edit that file -->

# pkgskills <a href="https://api2r.github.io/pkgskills/"><img src="man/figures/logo.png" align="right" height="318" alt="pkgskills website" /></a>

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/pkgskills)](https://CRAN.R-project.org/package=pkgskills)
[![Codecov test
coverage](https://codecov.io/gh/api2r/pkgskills/graph/badge.svg)](https://app.codecov.io/gh/api2r/pkgskills)
[![R-CMD-check](https://github.com/api2r/pkgskills/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/api2r/pkgskills/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

A collection of curated, opinionated skills and agent instructions to
improve agentic coding of R packages.

## Installation

You can install pkgskills from
[GitHub](https://github.com/api2r/pkgskills) with:

``` r
# install.packages("pak")
pak::pak("api2r/pkgskills")
```

## Usage

pkgskills installs `AGENTS.md` and curated skill files into an R package
project, giving AI coding agents the project-specific context they need
to contribute effectively. The quickest way to get started is a single
call to `use_ai()`:

``` r
pkgskills::use_ai()
```

This installs:

- **`AGENTS.md`** — a top-level context file describing your repository
  layout, standard workflow, and available skills.
- **A GitHub Copilot workflow** — so Copilot Coding Agent can work on
  your repository.
- **Eight skills** in `.agents/skills/` — opinionated guidance for
  creating issues, implementing issues, writing news bullets, writing R
  code, test-driven development, documenting functions, code search, and
  GitHub CLI usage.

You can also install skills from other R packages, local files, or URLs
with `use_skill()`, for example `use_skill("usethis:arg-checking")`.

See `vignette("pkgskills")` for a full walkthrough.

## Code of Conduct

Please note that the pkgskills project is released with a [Contributor
Code of
Conduct](https://api2r.github.io/pkgskills/CODE_OF_CONDUCT.html). By
contributing to this project, you agree to abide by its terms.
