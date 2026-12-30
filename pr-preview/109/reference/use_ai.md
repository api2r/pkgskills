# Set up the full AI agent suite for a project

Calls
[`use_agent()`](https://pkgskills.api2r.org/dev/reference/use_agent.md)
and
[`use_github_copilot()`](https://pkgskills.api2r.org/dev/reference/use_github_copilot.md)
unconditionally, then installs each skill in `skills`. Returns a named
list of all paths invisibly.

## Usage

``` r
use_ai(
  save_agent_as = "AGENTS.md",
  target_skills_dir = ".agents",
  use_skills_subdir = TRUE,
  overwrite = FALSE,
  open = rlang::is_interactive(),
  gh_token = gh::gh_token(),
  allowlist = default_allowlist(),
  skills = c("create-issue", "document", "github", "implement-issue", "news", "r-code",
    "search-code", "tdd-workflow")
)
```

## Arguments

- save_agent_as:

  (`character(1)`) Output path for `AGENTS.md`, relative to the project
  root. Passed to
  [`use_agent()`](https://pkgskills.api2r.org/dev/reference/use_agent.md)
  as `save_as`.

- target_skills_dir:

  (`character(1)`) Directory where skills will be installed. Passed to
  all `use_skill_*()` functions as `target_dir`. Defaults to
  `".agents"`, which is read by Posit Assistant and other agents that
  follow the [Agent Skills
  specification](https://agentskills.io/specification). Use `".github"`
  if you rely on a tool that only reads `.github/skills` (for example,
  GitHub's documentation suggests that Copilot code review on GitHub.com
  may). Skills previously installed to `.github/skills` are detected,
  and you will be prompted to remove them.

- use_skills_subdir:

  (`logical(1)`) Whether to place the skill folder under a `skills`
  subdirectory of `target_dir`. Defaults to `TRUE`, producing
  `.agents/skills/{skill}/SKILL.md`.

- overwrite:

  (`logical(1)`) Whether to overwrite existing file(s). Defaults to
  `FALSE`.

- open:

  (`logical(1)`) Whether to open the file after creation.

- gh_token:

  (`character(1)`) A GitHub personal access token. Defaults to
  [`gh::gh_token()`](https://gh.r-lib.org/reference/gh_token.html).

- allowlist:

  (`character`) Hostnames to add to the GitHub Copilot coding agent
  firewall allowlist. Defaults to
  [`default_allowlist()`](https://pkgskills.api2r.org/dev/reference/default_allowlist.md),
  a curated set of R and GitHub domains.

- skills:

  (`character`) Which skills to install. Defaults to all known skills.
  Pass a subset to install only specific skills, or `character(0)` for
  none.

## Value

A named list of paths returned by each wrapped function, invisibly.
Names match the function name that produced each path (e.g.
`list(use_agent = ..., use_github_copilot = ..., use_skill_create_issue = ..., ...)`).
Skills not selected are omitted.

## Examples

``` r
if (FALSE) { # interactive()

  use_ai()
}
```
