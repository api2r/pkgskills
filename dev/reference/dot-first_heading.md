# Find the first level-1 markdown heading

Find the first level-1 markdown heading

## Usage

``` r
.first_heading(lines)
```

## Arguments

- lines:

  (`character`) Lines of markdown.

## Value

(`character(1)`) The text of the heading, or `NULL` if there is none.
Headings inside fenced code blocks are ignored.
