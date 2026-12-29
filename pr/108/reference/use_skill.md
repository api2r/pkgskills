# Install a skill into a project

Installs a skill (a folder containing a `SKILL.md` file, per the [Agent
Skills specification](https://agentskills.io/specification)) into your
project and registers it in the `## Skills` table of `AGENTS.md`, if
that file exists. The skill can come from an installed R package
(including pkgskills itself), from a local file, or from a URL.

## Usage

``` r
use_skill(
  source,
  data = list(),
  source_type = c("auto", "package", "file", "url"),
  target_dir = ".agents",
  use_skills_subdir = TRUE,
  overwrite = FALSE,
  open = rlang::is_interactive(),
  call = caller_env()
)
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

- data:

  (`list`) Named list of whisker template variables used to render the
  skill. Skills are only rendered if `data` is not empty.

- source_type:

  (`character(1)`) How to interpret `source`. The default, `"auto"`,
  treats a string that starts with `http://` or `https://` as a URL, an
  existing file or folder as a file, a string of the form
  `"pkgname:skillname"` as a package skill, and anything else as a file.
  Set this explicitly if `"auto"` guesses wrong.

- target_dir:

  (`character(1)`) Directory where the skill will be installed, relative
  to the project root. Defaults to `".agents"`. Use `".github"` if you
  rely on a tool that only reads `.github/skills`.

- use_skills_subdir:

  (`logical(1)`) Whether to place the skill folder under a `skills`
  subdirectory of `target_dir`. Defaults to `TRUE`, producing
  `.agents/skills/{skill}/SKILL.md`.

- overwrite:

  (`logical(1)`) Whether to overwrite existing file(s). Defaults to
  `FALSE`.

- open:

  (`logical(1)`) Whether to open the file after creation.

- call:

  (`environment`) The caller environment for error messages.

## Value

The path to the installed skill file, invisibly.

## Details

The skill's name is read from the `name` field of its YAML front matter.
For skills without a `name` field, the name of the containing folder (or
the file name, without its extension) is used. The trigger phrase added
to `AGENTS.md` is read from `metadata: trigger:` in the front matter,
falling back to `description`.

Packages can ship skills in their `inst/skills/` directory, either as
`inst/skills/{skill}/SKILL.md` or as a single file,
`inst/skills/{skill}.md`. Skills from any source are accepted even if
their front matter is missing or incomplete (for example, the skills
shipped by usethis). A missing `name` is generated from the skill's
folder or file name. A missing `description`, and (if there is no front
matter at all) `metadata: trigger:`, are generated from the first
heading of the skill, or else its name. You are asked to edit generated
values.

If an older copy of the skill exists in `.github/skills/` (the default
location before pkgskills 0.1.0), you will be prompted to merge any
customizations into the new copy and delete the old one, so that your
project does not end up with duplicate skills. Any existing row for the
old copy in `AGENTS.md` is updated to point at the new location.

The top-level directory the skill is installed into is added to
`.Rbuildignore`.

## Examples

``` r
if (FALSE) { # interactive()

  use_skill("pkgskills:r-code")
  use_skill("usethis:arg-checking")
  use_skill("path/to/my-skill")
  use_skill("https://example.com/my-skill/SKILL.md")
}
```
