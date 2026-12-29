# Changelog

## pkgskills (development version)

- [`use_ai()`](https://pkgskills.api2r.org/dev/reference/use_ai.md) sets
  up AI agent support for a package in a single call, and
  [`update_ai()`](https://pkgskills.api2r.org/dev/reference/update_ai.md)
  refreshes it ([\#28](https://github.com/api2r/pkgskills/issues/28),
  [\#42](https://github.com/api2r/pkgskills/issues/42),
  [\#82](https://github.com/api2r/pkgskills/issues/82),
  [\#94](https://github.com/api2r/pkgskills/issues/94)).
- [`use_agent()`](https://pkgskills.api2r.org/dev/reference/use_agent.md)
  installs a structured `AGENTS.md` file for a package
  ([\#2](https://github.com/api2r/pkgskills/issues/2),
  [\#36](https://github.com/api2r/pkgskills/issues/36),
  [\#59](https://github.com/api2r/pkgskills/issues/59),
  [\#61](https://github.com/api2r/pkgskills/issues/61)).
- [`use_skill()`](https://pkgskills.api2r.org/dev/reference/use_skill.md)
  installs an agent skill from an installed R package (such as
  `"pkgskills:r-code"` or `"usethis:arg-checking"`), file, folder, or
  URL, and
  [`use_skill_create_issue()`](https://pkgskills.api2r.org/dev/reference/use_skill_create_issue.md),
  [`use_skill_document()`](https://pkgskills.api2r.org/dev/reference/use_skill_document.md),
  [`use_skill_github()`](https://pkgskills.api2r.org/dev/reference/use_skill_github.md),
  [`use_skill_implement_issue()`](https://pkgskills.api2r.org/dev/reference/use_skill_implement_issue.md),
  [`use_skill_news()`](https://pkgskills.api2r.org/dev/reference/use_skill_news.md),
  [`use_skill_r_code()`](https://pkgskills.api2r.org/dev/reference/use_skill_r_code.md),
  [`use_skill_search_code()`](https://pkgskills.api2r.org/dev/reference/use_skill_search_code.md),
  and
  [`use_skill_tdd_workflow()`](https://pkgskills.api2r.org/dev/reference/use_skill_tdd_workflow.md)
  install the built-in skills
  ([\#3](https://github.com/api2r/pkgskills/issues/3),
  [\#9](https://github.com/api2r/pkgskills/issues/9),
  [\#11](https://github.com/api2r/pkgskills/issues/11),
  [\#17](https://github.com/api2r/pkgskills/issues/17),
  [\#18](https://github.com/api2r/pkgskills/issues/18),
  [\#20](https://github.com/api2r/pkgskills/issues/20),
  [\#48](https://github.com/api2r/pkgskills/issues/48),
  [\#51](https://github.com/api2r/pkgskills/issues/51),
  [\#52](https://github.com/api2r/pkgskills/issues/52),
  [\#101](https://github.com/api2r/pkgskills/issues/101),
  [\#103](https://github.com/api2r/pkgskills/issues/103),
  [\#105](https://github.com/api2r/pkgskills/issues/105),
  [\#106](https://github.com/api2r/pkgskills/issues/106),
  [\#107](https://github.com/api2r/pkgskills/issues/107)).
- [`use_github_copilot()`](https://pkgskills.api2r.org/dev/reference/use_github_copilot.md)
  sets up GitHub Copilot for a package,
  [`use_github_copilot_code_review()`](https://pkgskills.api2r.org/dev/reference/use_github_copilot_code_review.md)
  configures Copilot code review, and
  [`use_github_copilot_whitelist()`](https://pkgskills.api2r.org/dev/reference/use_github_copilot_whitelist.md)
  configures the Copilot coding agent firewall allowlist
  ([\#25](https://github.com/api2r/pkgskills/issues/25),
  [\#44](https://github.com/api2r/pkgskills/issues/44),
  [\#79](https://github.com/api2r/pkgskills/issues/79),
  [\#84](https://github.com/api2r/pkgskills/issues/84),
  [\#89](https://github.com/api2r/pkgskills/issues/89)).
- [`vignette("pkgskills")`](https://pkgskills.api2r.org/dev/articles/pkgskills.md)
  provides a “Get Started” guide
  ([\#31](https://github.com/api2r/pkgskills/issues/31)).

## pkgskills 0.0.0.8000

- Temporary bullet so R CMD check is ok with NEWS.md before first
  release.
