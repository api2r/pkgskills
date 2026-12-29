# Find a scalar value in YAML front matter lines

Find a scalar value in YAML front matter lines

## Usage

``` r
.find_yaml_scalar(front_matter, field, nested = FALSE)
```

## Arguments

- front_matter:

  (`character`) Lines of YAML front matter.

- field:

  (`character(1)`) Field name to find.

- nested:

  (`logical(1)`) Whether to look for an indented field (one nested under
  a parent key, like `metadata`) instead of a top-level field.

## Value

(`character(1)`) The trimmed value for `field`, or `NULL` if the field
is not present.
