# Read the lines of a skill from its source

Read the lines of a skill from its source

## Usage

``` r
.read_skill_source(source, source_type, call = caller_env())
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

- source_type:

  (`character(1)`) How to interpret `source`. The default, `"auto"`,
  treats a string that starts with `http://` or `https://` as a URL, an
  existing file or folder as a file, a string of the form
  `"pkgname:skillname"` as a package skill, and anything else as a file.
  Set this explicitly if `"auto"` guesses wrong.

- call:

  (`environment`) The caller environment for error messages.

## Value

(`list`) With elements `lines` (`character`, the lines of the skill,
with any missing front matter filled in), `label` (`character(1)`, a
description of the source for error messages), and `generated`
(`character`, the names of the front matter fields that were generated).
