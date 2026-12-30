# Fill in missing front matter fields of a skill

Fill in missing front matter fields of a skill

## Usage

``` r
.complete_front_matter(lines, skill)
```

## Arguments

- lines:

  (`character`) Lines of the skill.

- skill:

  (`character(1)`) Skill name, e.g. `"create-issue"`. Determines the
  install subdirectory.

## Value

(`list`) With elements `lines` (`character`, the completed lines) and
`generated` (`character`, the names of the fields that were added).
