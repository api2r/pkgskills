# Find a skill file in a package's `skills` directory

Find a skill file in a package's `skills` directory

## Usage

``` r
.find_package_skill_path(skills_dir, skill)
```

## Arguments

- skills_dir:

  (`character(1)`) Path to a package's `skills` directory.

- skill:

  (`character(1)`) Skill name, e.g. `"create-issue"`. Determines the
  install subdirectory.

## Value

(`character(1)`) Path to the skill file, or `NULL` if there is none.
