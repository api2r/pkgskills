# Write skill lines to a file, rendering them as a template if requested

Write skill lines to a file, rendering them as a template if requested

## Usage

``` r
.write_skill(lines, path, data, render, open)
```

## Arguments

- lines:

  (`character`) Lines of the skill.

- path:

  (`character(1)`) Absolute path to write to.

- data:

  (`list`) Named list of whisker template variables for rendering.

- render:

  (`logical(1)`) Whether to render `lines` with whisker.

- open:

  (`logical(1)`) Whether to open the file after creation.

## Value

`path`, invisibly.
