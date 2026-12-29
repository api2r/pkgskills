# pkgskills (development version)

* `use_ai()` sets up AI agent support for a package in a single call, and `update_ai()` refreshes it (#28, #42, #82, #94).
* `use_agent()` installs a structured `AGENTS.md` file for a package (#2, #36, #59, #61).
* `use_skill()` installs an agent skill from an installed R package (such as `"pkgskills:r-code"` or `"usethis:arg-checking"`), file, folder, or URL, and `use_skill_create_issue()`, `use_skill_document()`, `use_skill_github()`, `use_skill_implement_issue()`, `use_skill_news()`, `use_skill_r_code()`, `use_skill_search_code()`, and `use_skill_tdd_workflow()` install the built-in skills (#3, #9, #11, #17, #18, #20, #48, #51, #52, #101, #103, #105, #106, #107).
* `use_github_copilot()` sets up GitHub Copilot for a package, `use_github_copilot_code_review()` configures Copilot code review, and `use_github_copilot_whitelist()` configures the Copilot coding agent firewall allowlist (#25, #44, #79, #84, #89).
* `vignette("pkgskills")` provides a "Get Started" guide (#31).

# pkgskills 0.0.0.8000

* Temporary bullet so R CMD check is ok with NEWS.md before first release.
