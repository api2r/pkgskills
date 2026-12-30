# Read the lines of a URL

Thin wrapper around
[`readLines()`](https://rdrr.io/r/base/readLines.html) to facilitate
mocking in tests.

## Usage

``` r
.read_url_lines(url)
```

## Arguments

- url:

  (`character(1)`) A URL.

## Value

(`character`) The lines at `url`.
