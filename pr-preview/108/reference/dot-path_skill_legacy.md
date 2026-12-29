# Build the project-relative path where older pkgskills versions installed a skill

Build the project-relative path where older pkgskills versions installed
a skill

## Usage

``` r
.path_skill_legacy(skill)
```

## Arguments

- skill:

  (`character(1)`) Skill name, e.g. `"create-issue"`. Determines the
  install subdirectory.

## Value

(`character(1)`) Relative path to the legacy `SKILL.md` file.
