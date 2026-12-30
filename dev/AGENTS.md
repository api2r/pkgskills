# AGENTS.md

## Repository overview

**pkgskills** — AI Skills for R Package Development

A collection of curated, opinionated skills and agent instructions to
improve agentic coding of R packages.

<https://github.com/api2r/pkgskills>,
<https://api2r.github.io/pkgskills/>

### Overall structure

The project follows standard R package conventions with these key
directories:

pkgskills/ ├── R/ \# R source code │ ├── pkgskills-package.R \#
Auto-generated package docs │ ├── aaa-shared_params.R \# Shared
`@inheritParams` definitions │ ├── aaa-conditions.R \# Auto-generated
package docs │ ├── utils.R \# Shared internal helpers │ └── \*.R \#
Function definitions, 1 file ~= 1 exported function ├── inst/ │ ├──
skills/ \# Skills shipped to users (installed with use_skill()) │ └──
templates/ \# Templates for agent setup ├── .github/ │ ├──
ISSUE_TEMPLATE/ \# GitHub issue templates │ └── workflows/ \# CI/CD
configurations ├── .agents/ │ └── skills/ \# Agent skill definitions ├──
tests/testthat/ \# Test suite ├── man/ \# Generated documentation ├──
AGENTS.md \# Main agent setup file ├── DESCRIPTION \# Package metadata
├── NAMESPACE \# Auto-generated export information ├── NEWS.md \#
Changelog └── Various config files \# .gitignore, codecov.yml, etc.

------------------------------------------------------------------------

## Standard workflow

For any feature, fix, or refactor:

1.  **Update packages**:
    [`pak::pak()`](https://pak.r-lib.org/reference/pak.html)

2.  **Run tests** — confirm passing before changes:
    `devtools::test(reporter = "check")`. If any fail, stop and ask.

3.  **Plan** — identify affected R files; check if new exports are
    needed (→ r-code skill).

4.  **Test first** — write failing test, then implement (→ tdd-workflow
    skill): `devtools::test(filter = "name", reporter = "check")`.

5.  **Implement** — minimal code to pass tests.

6.  **Refactor** — clean up, keep tests green.

7.  **Document** — use the document skill for new/changed exports.

8.  **Verify**:

    ``` r
    devtools::test(reporter = "check")
    covr_res <- devtools:::test_coverage_active_file("R/file_name.R")
    which(purrr::map_int(covr_res, "value") == 0)
    ```

    Run `air format .`, then once before wrapping up:
    `devtools::check(error_on = "warning")` (as a separate call, so the
    full check doesn’t run if there are test failures). Resolve
    warnings, errors, and NOTEs.

9.  **News** — update `NEWS.md` (→ news skill). Add a bullet at the top
    of the dev section: user-facing, one line, function name first,
    ending with `(#N).`; never guess an issue number.

------------------------------------------------------------------------

## Skills

Load skills from @.agents/skills when the user triggers them.

| Triggers | Path |
|----|----|
| create GitHub issues | @.agents/skills/create-issue/SKILL.md |
| implement issue / work on \#NNN | @.agents/skills/implement-issue/SKILL.md |
| search / rewrite code | @.agents/skills/search-code/SKILL.md |
| writing R functions / API design / error handling | @.agents/skills/r-code/SKILL.md |
| writing or reviewing tests | @.agents/skills/tdd-workflow/SKILL.md |
| document functions | @.agents/skills/document/SKILL.md |
| add a NEWS bullet / update NEWS.md | @.agents/skills/news/SKILL.md |

------------------------------------------------------------------------

## General

- R console: use `--quiet --vanilla`.
- Always run `air format .` after generating or editing R code.
- Comments explain *why*, not *what*.
- Do not remove comments ending in `----` (RStudio document outline
  markers) or `# nocov` comments (code coverage exclusions).
- Use sentence case for headings and US English.
- When writing or reviewing code, load relevant skills (usually
  `r-code`, `tdd-workflow`, `document`).
