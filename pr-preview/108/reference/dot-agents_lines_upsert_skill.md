# Compute updated AGENTS.md lines with a skill row upserted

Compute updated AGENTS.md lines with a skill row upserted

## Usage

``` r
.agents_lines_upsert_skill(
  path,
  trigger,
  save_as,
  legacy_save_as = NULL,
  call = caller_env()
)
```

## Arguments

- path:

  (`character(1)`) Path to `AGENTS.md`.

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

(`character`) Updated lines.
