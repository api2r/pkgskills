# AGENTS.md

## Repository overview

**{{{Package}}}** — {{{Title}}}{{#Description}}

{{{Description}}}{{/Description}}{{#URL}}

{{{URL}}}{{/URL}}

### Overall structure

The project follows standard R package conventions with these key directories:

{{{Package}}}/
├── R/                          # R source code
│   ├── {{{Package}}}-package.R # Auto-generated package docs
│   └── *.R                     # Function definitions, 1 file ~= 1 exported function
├── .github/
│   ├── ISSUE_TEMPLATE/         # GitHub issue templates
│   └── workflows/              # CI/CD configurations
├── .agents/
│   └── skills/                 # Agent skill definitions
├── tests/testthat/             # Test suite
├── man/                        # Generated documentation
├── AGENTS.md                   # Main agent setup file
├── DESCRIPTION                 # Package metadata
├── NAMESPACE                   # Auto-generated export information
├── NEWS.md                     # Changelog
└── Various config files        # .gitignore, codecov.yml, etc.

---

## Standard workflow

For any feature, fix, or refactor:

1. **Update packages**: `pak::pak()`
2. **Run tests** — confirm passing before changes: `devtools::test(reporter = "check")`. If any fail, stop and ask.
3. **Plan** — identify affected R files; check if new exports are needed.
4. **Test first** — write failing test, then implement: `devtools::test(filter = "name", reporter = "check")`.
5. **Implement** — minimal code to pass tests.
6. **Refactor** — clean up, keep tests green.
7. **Document** — document any new or changed exports.
8. **Verify**: Run `devtools::test(reporter = "check")`, then `devtools::check(error_on = "warning")` (as separate calls so the full check doesn't run if there are test failures). Resolve warnings, errors, and NOTEs.
9. **News** — update `NEWS.md` (see the news skill, if installed). Add a bullet at the top of the dev section: user-facing, one line, function name first, ending with `(#N).`; never guess an issue number.

---

## General

- R console: use `--quiet --vanilla`.
- Always run `air format .` after generating or editing R code.
- Comments explain *why*, not *what*.
- Do not remove comments ending in `----` (RStudio document outline markers) or `# nocov` comments (code coverage exclusions).
- Use sentence case for headings and US English.
