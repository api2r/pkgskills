# Guess a skill's name from where it lives

Guess a skill's name from where it lives

## Usage

``` r
.default_skill_name(path)
```

## Arguments

- path:

  (`character(1)`) A file path or URL path to a skill file.

## Value

(`character(1)`) The name of the containing folder if the file is called
`SKILL.md`, otherwise the file name without its extension.
