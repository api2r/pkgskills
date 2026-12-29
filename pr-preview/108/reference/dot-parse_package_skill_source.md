# Split a package skill source into package and skill names

Split a package skill source into package and skill names

## Usage

``` r
.parse_package_skill_source(source, call = caller_env())
```

## Arguments

- source:

  (`character(1)`) Where to find the skill. Interpreted according to
  `source_type`:

  - `"package"`: The package and name of a skill shipped by an installed
    R package, separated by a colon, such as `"pkgskills:r-code"`. This
    is the same colon that Rd uses to link to a non-exported file in a
    package (`\link[pkg:file]{text}`).

  - `"file"`: The path to a `SKILL.md` file, or to a folder that
    contains one.

  - `"url"`: The URL of a `SKILL.md` file. GitHub `blob` URLs are
    converted to their raw equivalent.

  Objects such as
  [`fs::path()`](https://fs.r-lib.org/reference/path.html) or
  [`glue::glue()`](https://glue.tidyverse.org/reference/glue.html)
  results are accepted.

- call:

  (`environment`) The caller environment for error messages.

## Value

(`list`) With elements `package` and `skill`, both `character(1)`.
