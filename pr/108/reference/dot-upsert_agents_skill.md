# Upsert a skill row in the \## Skills table of AGENTS.md

Upsert a skill row in the \## Skills table of AGENTS.md

## Usage

``` r
.upsert_agents_skill(
  trigger,
  save_as,
  legacy_save_as = NULL,
  call = caller_env()
)
```

## Arguments

- trigger:

  (`character(1)`) Trigger phrase for the skill.

- save_as:

  (`character(1)`) Output file path, relative to the project root.

- legacy_save_as:

  (`character(1)`) Project-relative path where older versions of
  pkgskills installed the skill (`.github/skills/{skill}/SKILL.md`), or
  `NULL` for none.

- call:

  (`environment`) The caller environment for error messages.

## Value

The path to `AGENTS.md`, invisibly, or `NULL` invisibly if `AGENTS.md`
does not exist.
