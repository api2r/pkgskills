# Abort because a package does not contain a skill

Abort because a package does not contain a skill

## Usage

``` r
.abort_skill_not_in_package(skills_dir, parts, call = caller_env())
```

## Arguments

- skills_dir:

  (`character(1)`) Path to a package's `skills` directory.

- parts:

  (`list`) A package skill source, from
  [`.parse_package_skill_source()`](https://pkgskills.api2r.org/dev/reference/dot-parse_package_skill_source.md).

- call:

  (`environment`) The caller environment for error messages.

## Value

Does not return.
