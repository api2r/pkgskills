# pkgskills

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
call to
[`use_ai()`](https://pkgskills.api2r.org/dev/reference/use_ai.md):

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
with
[`use_skill()`](https://pkgskills.api2r.org/dev/reference/use_skill.md),
for example `use_skill("usethis:arg-checking")`.

See
[`vignette("pkgskills")`](https://pkgskills.api2r.org/dev/articles/pkgskills.md)
for a full walkthrough.

## Code of Conduct

Please note that the pkgskills project is released with a [Contributor
Code of
Conduct](https://api2r.github.io/pkgskills/CODE_OF_CONDUCT.html). By
contributing to this project, you agree to abide by its terms.
