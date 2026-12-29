# Inform the user about a legacy copy of a skill

Inform the user about a legacy copy of a skill

## Usage

``` r
.inform_legacy_skill(legacy_save_as, save_as, call = caller_env())
```

## Arguments

- legacy_save_as:

  (`character(1)`) Project-relative path where older versions of
  pkgskills installed the skill (`.github/skills/{skill}/SKILL.md`), or
  `NULL` for none.

- save_as:

  (`character(1)`) Output file path, relative to the project root.

- call:

  (`environment`) The caller environment for error messages.

## Value

`NULL`, invisibly. Called for the side effect of a message if the legacy
file exists and differs from `save_as`.
