# Add a new skill row to AGENTS.md lines

Add a new skill row to AGENTS.md lines

## Usage

``` r
.agents_lines_add_skill_row(lines, new_row)
```

## Arguments

- lines:

  (`character`) Lines of a file, as returned by
  [`readLines()`](https://rdrr.io/r/base/readLines.html).

- new_row:

  (`character(1)`) A pre-built skill row string, as produced by
  [`.make_skill_row()`](https://pkgskills.api2r.org/dev/reference/dot-make_skill_row.md).

## Value

(`character`) Updated lines.
