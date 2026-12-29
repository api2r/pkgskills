#' Install a skill into a project
#'
#' Installs a skill (a folder containing a `SKILL.md` file, per the [Agent
#' Skills specification](https://agentskills.io/specification)) into your
#' project and registers it in the `## Skills` table of `AGENTS.md`, if that
#' file exists. The skill can come from an installed R package (including
#' pkgskills itself), from a local file, or from a URL.
#'
#' The skill's name is read from the `name` field of its YAML front matter. For
#' skills without a `name` field, the name of the containing folder (or the file
#' name, without its extension) is used. The trigger phrase added to `AGENTS.md`
#' is read from `metadata: trigger:` in the front matter, falling back to
#' `description`.
#'
#' Packages can ship skills in their `inst/skills/` directory, either as
#' `inst/skills/{skill}/SKILL.md` or as a single file, `inst/skills/{skill}.md`.
#' Skills from any source are accepted even if their front matter is missing or
#' incomplete (for example, the skills shipped by usethis). A missing `name` is
#' generated from the skill's folder or file name. A missing `description`, and
#' (if there is no front matter at all) `metadata: trigger:`, are generated from
#' the first heading of the skill, or else its name. You are asked to edit
#' generated values.
#'
#' If an older copy of the skill exists in `.github/skills/` (the default
#' location before pkgskills 0.1.0), you will be prompted to merge any
#' customizations into the new copy and delete the old one, so that your project
#' does not end up with duplicate skills. Any existing row for the old copy in
#' `AGENTS.md` is updated to point at the new location.
#'
#' The top-level directory the skill is installed into is added to
#' `.Rbuildignore`.
#'
#' @param source (`character(1)`) Where to find the skill. Interpreted according
#'   to `source_type`:
#'   * `"package"`: The package and name of a skill shipped by an installed R
#'     package, separated by a colon, such as `"pkgskills:r-code"`. This is the
#'     same colon that Rd uses to link to a non-exported file in a package
#'     (`\link[pkg:file]{text}`).
#'   * `"file"`: The path to a `SKILL.md` file, or to a folder that contains
#'     one.
#'   * `"url"`: The URL of a `SKILL.md` file. GitHub `blob` URLs are converted
#'     to their raw equivalent.
#'
#'   Objects such as [fs::path()] or [glue::glue()] results are accepted.
#' @param source_type (`character(1)`) How to interpret `source`. The default,
#'   `"auto"`, treats a string that starts with `http://` or `https://` as a
#'   URL, an existing file or folder as a file, a string of the form
#'   `"pkgname:skillname"` as a package skill, and anything else as a file. Set
#'   this explicitly if `"auto"` guesses wrong.
#' @param data (`list`) Named list of whisker template variables used to render
#'   the skill. Skills are only rendered if `data` is not empty.
#' @inheritParams .shared-params
#' @returns The path to the installed skill file, invisibly.
#' @export
#' @examplesIf interactive()
#'
#'   use_skill("pkgskills:r-code")
#'   use_skill("usethis:arg-checking")
#'   use_skill("path/to/my-skill")
#'   use_skill("https://example.com/my-skill/SKILL.md")
use_skill <- function(
  source,
  data = list(),
  source_type = c("auto", "package", "file", "url"),
  target_dir = ".agents",
  use_skills_subdir = TRUE,
  overwrite = FALSE,
  open = rlang::is_interactive(),
  call = caller_env()
) {
  source_type <- rlang::arg_match(source_type, error_call = call)
  source <- as.character(stbl::to_character_scalar(source, call = call))
  data <- stbl::to_list(data, call = call)
  if (source_type == "auto") {
    source_type <- .detect_skill_source_type(source)
  }

  skill_source <- .read_skill_source(source, source_type, call = call)
  front_matter <- .parse_yaml_front_matter(
    skill_source$lines,
    skill_source$label,
    call = call
  )
  skill <- .skill_name(front_matter)
  trigger <- .skill_trigger(front_matter)

  save_as <- .path_skill_save_as(
    skill,
    target_dir = target_dir,
    use_skills_subdir = use_skills_subdir,
    call = call
  )
  save_as_absolute <- .path_proj_save_as(save_as, overwrite, call = call)

  .write_skill(
    skill_source$lines,
    save_as_absolute,
    data = data,
    render = length(data) > 0L,
    open = open
  )
  usethis::use_build_ignore(.skill_build_ignore_entry(save_as))
  legacy_save_as <- .path_skill_legacy(skill)
  .upsert_agents_skill(trigger, save_as, legacy_save_as, call = call)
  .pkg_inform(
    "Skill {.file {save_as}} installed.",
    c("ai_implementation", "skill")
  )
  .inform_generated_front_matter(skill_source$generated, save_as)
  .inform_legacy_skill(legacy_save_as, save_as, call = call)
  invisible(save_as_absolute)
}

#' Guess how a skill source should be interpreted
#'
#' @param source (`character(1)`) The skill source.
#' @returns (`character(1)`) One of `"url"`, `"file"`, or `"package"`.
#' @keywords internal
.detect_skill_source_type <- function(source) {
  if (stringr::str_detect(source, "^https?://")) {
    return("url")
  }
  if (fs::file_exists(source) || fs::dir_exists(source)) {
    return("file")
  }
  if (.is_package_skill_source(source)) {
    return("package")
  }
  "file"
}

#' Check whether a string has the form `pkgname:skillname`
#'
#' @param source (`character(1)`) The skill source.
#' @returns (`logical(1)`) Whether `source` looks like a package skill.
#' @keywords internal
.is_package_skill_source <- function(source) {
  stringr::str_detect(
    source,
    "^[A-Za-z][A-Za-z0-9.]*[A-Za-z0-9]:[^:/\\\\]+$"
  )
}

#' Read the lines of a skill from its source
#'
#' @inheritParams use_skill
#' @inheritParams .shared-params
#' @returns (`list`) With elements `lines` (`character`, the lines of the skill,
#'   with any missing front matter filled in), `label` (`character(1)`, a
#'   description of the source for error messages), and `generated`
#'   (`character`, the names of the front matter fields that were generated).
#' @keywords internal
.read_skill_source <- function(source, source_type, call = caller_env()) {
  raw <- switch(
    source_type,
    package = .read_skill_source_package(source, call = call),
    file = .read_skill_source_file(source, call = call),
    url = .read_skill_source_url(source, call = call)
  )
  completed <- .complete_front_matter(raw$lines, raw$default_name)
  list(
    lines = completed$lines,
    label = raw$label,
    generated = completed$generated
  )
}

#' Read a skill from an installed package
#'
#' @inheritParams .read_skill_source
#' @inherit .read_skill_source_file return
#' @keywords internal
.read_skill_source_package <- function(source, call = caller_env()) {
  parts <- .parse_package_skill_source(source, call = call)
  skills_dir <- .path_package_skills(parts$package, call = call)
  path <- .find_package_skill_path(skills_dir, parts$skill)
  if (is.null(path)) {
    .abort_skill_not_in_package(skills_dir, parts, call = call)
  }
  list(
    lines = readLines(path, warn = FALSE, encoding = "UTF-8"),
    label = path,
    default_name = parts$skill
  )
}

#' Split a package skill source into package and skill names
#'
#' @inheritParams .read_skill_source
#' @returns (`list`) With elements `package` and `skill`, both `character(1)`.
#' @keywords internal
.parse_package_skill_source <- function(source, call = caller_env()) {
  if (!.is_package_skill_source(source)) {
    .pkg_abort(
      c(
        "{.arg source} must have the form {.val pkgname:skillname}.",
        "x" = "Can't interpret {.val {source}} as a package skill."
      ),
      "invalid_package_source",
      call = call
    )
  }
  parts <- stringr::str_split_1(source, ":")
  list(package = parts[[1L]], skill = parts[[2L]])
}

#' Find the `skills` directory of an installed package
#'
#' @param package (`character(1)`) Package name.
#' @inheritParams .shared-params
#' @returns (`character(1)`) Path to the package's `skills` directory.
#' @keywords internal
.path_package_skills <- function(package, call = caller_env()) {
  if (!nzchar(system.file(package = package))) {
    .pkg_abort(
      "Package {.pkg {package}} is not installed.",
      "package_not_found",
      call = call
    )
  }
  skills_dir <- tryCatch(
    fs::path_package(package, "skills"),
    error = function(e) NULL
  )
  if (is.null(skills_dir)) {
    .pkg_abort(
      "Package {.pkg {package}} does not contain any skills.",
      "no_package_skills",
      call = call
    )
  }
  skills_dir
}

#' Find a skill file in a package's `skills` directory
#'
#' @param skills_dir (`character(1)`) Path to a package's `skills` directory.
#' @inheritParams .shared-params
#' @returns (`character(1)`) Path to the skill file, or `NULL` if there is none.
#' @keywords internal
.find_package_skill_path <- function(skills_dir, skill) {
  candidates <- c(
    fs::path(skills_dir, skill, "SKILL.md"),
    fs::path(skills_dir, paste0(skill, ".md"))
  )
  found <- candidates[fs::file_exists(candidates)]
  if (!length(found)) {
    return(NULL)
  }
  found[[1L]]
}

#' List the names of the skills in a package's `skills` directory
#'
#' @inheritParams .find_package_skill_path
#' @returns (`character`) Skill names, from both supported layouts.
#' @keywords internal
.package_skill_names <- function(skills_dir) {
  folders <- fs::dir_ls(skills_dir, type = "directory")
  folders <- folders[fs::file_exists(fs::path(folders, "SKILL.md"))]
  files <- fs::dir_ls(skills_dir, type = "file", glob = "*.md")
  sort(unique(c(
    as.character(fs::path_file(folders)),
    as.character(fs::path_ext_remove(fs::path_file(files)))
  )))
}

#' Abort because a package does not contain a skill
#'
#' @param parts (`list`) A package skill source, from
#'   `.parse_package_skill_source()`.
#' @inheritParams .find_package_skill_path
#' @inheritParams .shared-params
#' @returns Does not return.
#' @keywords internal
.abort_skill_not_in_package <- function(
  skills_dir,
  parts,
  call = caller_env()
) {
  package <- parts$package
  skill <- parts$skill
  available <- .package_skill_names(skills_dir)
  .pkg_abort(
    c(
      "Skill {.val {skill}} not found in package {.pkg {package}}.",
      "i" = "Available skills: {.val {available}}."
    ),
    "skill_not_found",
    call = call
  )
}

#' Fill in missing front matter fields of a skill
#'
#' @param lines (`character`) Lines of the skill.
#' @inheritParams .shared-params
#' @returns (`list`) With elements `lines` (`character`, the completed lines)
#'   and `generated` (`character`, the names of the fields that were added).
#' @keywords internal
.complete_front_matter <- function(lines, skill) {
  delim_idx <- which(lines == "---")
  has_front_matter <- length(delim_idx) >= 2L && delim_idx[[1L]] == 1L
  front_matter <- character()
  body <- lines
  if (has_front_matter) {
    front_matter <- lines[rlang::seq2(2L, delim_idx[[2L]] - 1L)]
    body <- lines[rlang::seq2(delim_idx[[2L]] + 1L, length(lines))]
  }
  description <- .first_heading(body) %||% skill
  generated <- character()
  if (is.null(.find_yaml_scalar(front_matter, "name"))) {
    front_matter <- c(front_matter, paste0("name: ", skill))
    generated <- c(generated, "name")
  }
  if (is.null(.find_yaml_scalar(front_matter, "description"))) {
    front_matter <- c(
      front_matter,
      paste0("description: ", .yaml_quote(description))
    )
    generated <- c(generated, "description")
  }
  if (!has_front_matter) {
    front_matter <- c(
      front_matter,
      "metadata:",
      paste0("  trigger: ", .yaml_quote(description))
    )
    generated <- c(generated, "trigger")
    body <- c("", body)
  }
  if (!length(generated)) {
    return(list(lines = lines, generated = generated))
  }
  list(lines = c("---", front_matter, "---", body), generated = generated)
}

#' Find the first level-1 markdown heading
#'
#' @param lines (`character`) Lines of markdown.
#' @returns (`character(1)`) The text of the heading, or `NULL` if there is
#'   none. Headings inside fenced code blocks are ignored.
#' @keywords internal
.first_heading <- function(lines) {
  in_fence <- cumsum(stringr::str_detect(lines, "^\\s*```")) %% 2L == 1L
  headings <- stringr::str_subset(lines[!in_fence], "^# ")
  if (!length(headings)) {
    return(NULL)
  }
  trimws(stringr::str_remove(headings[[1L]], "^# "))
}

#' Quote a string as a YAML double-quoted scalar
#'
#' @param x (`character(1)`) A string.
#' @returns (`character(1)`) `x` in double quotes, with backslashes and double
#'   quotes escaped.
#' @keywords internal
.yaml_quote <- function(x) {
  x <- stringr::str_replace_all(x, "([\\\\\"])", "\\\\\\1")
  paste0("\"", x, "\"")
}

#' Inform the user about generated front matter
#'
#' @param generated (`character`) Names of the generated fields.
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly. Called for the side effect of a message if any
#'   fields were generated.
#' @keywords internal
.inform_generated_front_matter <- function(generated, save_as) {
  if (length(generated)) {
    .pkg_inform(
      c(
        "Generated front matter ({.field {generated}}) for {.file {save_as}}.",
        "i" = paste(
          "Edit the {.field description} and {.field metadata: trigger} so",
          "your agents know when to use this skill."
        )
      ),
      c("ai_implementation", "front_matter_generated")
    )
  }
  invisible(NULL)
}

#' Read a skill from a local file or folder
#'
#' @inheritParams .read_skill_source
#' @returns (`list`) With elements `lines` (`character`, the lines of the
#'   skill), `label` (`character(1)`, a description of the source for error
#'   messages), and `default_name` (`character(1)`, the skill name to use if the
#'   front matter has none).
#' @keywords internal
.read_skill_source_file <- function(source, call = caller_env()) {
  path <- if (fs::dir_exists(source)) fs::path(source, "SKILL.md") else source
  if (!fs::file_exists(path)) {
    .pkg_abort(
      "Skill file not found: {.file {path}}.",
      "skill_not_found",
      call = call
    )
  }
  list(
    lines = readLines(path, warn = FALSE, encoding = "UTF-8"),
    label = path,
    default_name = .default_skill_name(fs::path_abs(path))
  )
}

#' Guess a skill's name from where it lives
#'
#' @param path (`character(1)`) A file path or URL path to a skill file.
#' @returns (`character(1)`) The name of the containing folder if the file is
#'   called `SKILL.md`, otherwise the file name without its extension.
#' @keywords internal
.default_skill_name <- function(path) {
  if (fs::path_file(path) == "SKILL.md") {
    return(fs::path_file(fs::path_dir(path)))
  }
  fs::path_ext_remove(fs::path_file(path))
}

#' Read a skill from a URL
#'
#' @inheritParams .read_skill_source
#' @inherit .read_skill_source_file return
#' @keywords internal
.read_skill_source_url <- function(source, call = caller_env()) {
  url <- .normalize_skill_url(source)
  lines <- tryCatch(
    .read_url_lines(url),
    error = function(e) {
      .pkg_abort(
        "Can't read skill from {.url {url}}.",
        "url_read_failed",
        parent = e,
        call = call
      )
    }
  )
  path <- stringr::str_remove(url, "[?#].*$")
  list(
    lines = lines,
    label = url,
    default_name = .default_skill_name(path)
  )
}

#' Convert GitHub blob URLs to raw content URLs
#'
#' @param url (`character(1)`) A URL.
#' @returns (`character(1)`) The raw-content URL if `url` is a GitHub `blob`
#'   URL, otherwise `url` unchanged.
#' @keywords internal
.normalize_skill_url <- function(url) {
  pattern <- "^https://github\\.com/([^/]+)/([^/]+)/blob/(.+)$"
  stringr::str_replace(
    url,
    pattern,
    "https://raw.githubusercontent.com/\\1/\\2/\\3"
  )
}

#' Read the lines of a URL
#'
#' Thin wrapper around [readLines()] to facilitate mocking in tests.
#'
#' @param url (`character(1)`) A URL.
#' @returns (`character`) The lines at `url`.
#' @keywords internal
.read_url_lines <- function(url) {
  # nocov start
  con <- base::url(url, encoding = "UTF-8")
  on.exit(close(con))
  readLines(con, warn = FALSE)
  # nocov end
}

#' Determine a skill's name
#'
#' @param front_matter (`character`) Lines of YAML front matter.
#' @returns (`character(1)`) The skill name.
#' @keywords internal
.skill_name <- function(front_matter) {
  .find_yaml_scalar(front_matter, "name")
}

#' Determine a skill's trigger phrase
#'
#' @inheritParams .skill_name
#' @returns (`character(1)`) The trigger phrase.
#' @keywords internal
.skill_trigger <- function(front_matter) {
  .find_yaml_scalar(front_matter, "trigger", nested = TRUE) %||%
    .find_yaml_scalar(front_matter, "trigger") %||%
    .find_yaml_scalar(front_matter, "description")
}

#' Write skill lines to a file, rendering them as a template if requested
#'
#' @param lines (`character`) Lines of the skill.
#' @param path (`character(1)`) Absolute path to write to.
#' @param render (`logical(1)`) Whether to render `lines` with whisker.
#' @inheritParams .shared-params
#' @returns `path`, invisibly.
#' @keywords internal
.write_skill <- function(lines, path, data, render, open) {
  if (render) {
    rendered <- whisker::whisker.render(paste(lines, collapse = "\n"), data)
    lines <- strsplit(rendered, "\n", fixed = TRUE)[[1L]]
  }
  fs::dir_create(fs::path_dir(path))
  usethis::write_over(path, lines, overwrite = TRUE)
  if (open) {
    usethis::edit_file(path)
  }
  invisible(path)
}

#' Build the project-relative save path for a skill file
#'
#' @inheritParams .shared-params
#' @returns (`character(1)`) Relative path to the `SKILL.md` file within the
#'   project.
#' @keywords internal
.path_skill_save_as <- function(
  skill,
  target_dir = ".agents",
  use_skills_subdir = TRUE,
  call = caller_env()
) {
  skill <- stbl::to_character_scalar(skill, call = call)
  target_dir <- stbl::to_character_scalar(target_dir, call = call)
  use_skills_subdir <- stbl::to_lgl_scalar(use_skills_subdir, call = call)
  if (use_skills_subdir) {
    target_dir <- fs::path(target_dir, "skills")
  }
  fs::path(target_dir, skill, "SKILL.md")
}

#' Build the project-relative path where older pkgskills versions installed a
#' skill
#'
#' @inheritParams .shared-params
#' @returns (`character(1)`) Relative path to the legacy `SKILL.md` file.
#' @keywords internal
.path_skill_legacy <- function(skill) {
  fs::path(".github", "skills", skill, "SKILL.md")
}

#' Choose the entry to add to `.Rbuildignore` for a skill
#'
#' @inheritParams .shared-params
#' @returns (`character(1)`) The top-level directory of `save_as`.
#' @keywords internal
.skill_build_ignore_entry <- function(save_as) {
  fs::path_split(fs::path_norm(save_as))[[1L]][[1L]]
}

#' Inform the user about a legacy copy of a skill
#'
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly. Called for the side effect of a message if the
#'   legacy file exists and differs from `save_as`.
#' @keywords internal
.inform_legacy_skill <- function(legacy_save_as, save_as, call = caller_env()) {
  same_path <- fs::path_norm(legacy_save_as) == fs::path_norm(save_as)
  if (!same_path && fs::file_exists(usethis::proj_path(legacy_save_as))) {
    .pkg_inform(
      c(
        "Found an older copy of this skill at {.file {legacy_save_as}}.",
        "i" = paste(
          "Merge any customizations into {.file {save_as}}, then delete the",
          "old copy so your agents don't see duplicate skills."
        )
      ),
      c("ai_implementation", "legacy_skill")
    )
  }
  invisible(NULL)
}

#' Upsert a skill row in the ## Skills table of AGENTS.md
#'
#' @inheritParams .shared-params
#' @returns The path to `AGENTS.md`, invisibly, or `NULL` invisibly if
#'   `AGENTS.md` does not exist.
#' @keywords internal
.upsert_agents_skill <- function(
  trigger,
  save_as,
  legacy_save_as = NULL,
  call = caller_env()
) {
  agents_path <- usethis::proj_path("AGENTS.md")
  if (!fs::file_exists(agents_path)) {
    return(invisible(NULL))
  }

  writeLines(
    .agents_lines_upsert_skill(
      agents_path,
      trigger,
      save_as,
      legacy_save_as,
      call = call
    ),
    agents_path
  )
  invisible(agents_path)
}

#' Compute updated AGENTS.md lines with a skill row upserted
#'
#' @param path (`character(1)`) Path to `AGENTS.md`.
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_upsert_skill <- function(
  path,
  trigger,
  save_as,
  legacy_save_as = NULL,
  call = caller_env()
) {
  save_as <- stbl::to_character_scalar(save_as, call = call)
  lines <- readLines(path, warn = FALSE)
  new_row <- .make_skill_row(trigger, save_as, call = call)

  existing_idx <- .find_skill_row_idx(lines, save_as)
  if (!length(existing_idx) && !is.null(legacy_save_as)) {
    existing_idx <- .find_skill_row_idx(lines, legacy_save_as)
  }
  if (length(existing_idx)) {
    return(.agents_lines_replace_row(lines, existing_idx, new_row))
  }
  .agents_lines_add_skill_row(lines, new_row)
}

#' Add a new skill row to AGENTS.md lines
#'
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_add_skill_row <- function(lines, new_row) {
  section_idx <- .find_skills_section_idx(lines)
  if (!length(section_idx)) {
    return(.agents_lines_append_section(lines, new_row))
  }
  .agents_lines_add_to_section(lines, section_idx, new_row)
}

#' Add a skill row to an existing ## Skills section
#'
#' @param section_idx (`integer(1)`) Index of the `## Skills` heading line.
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_add_to_section <- function(lines, section_idx, new_row) {
  last_row_idx <- .find_table_last_row_idx(lines, section_idx)
  if (!length(last_row_idx)) {
    return(.agents_lines_insert_table(lines, section_idx, new_row))
  }
  .agents_lines_append_row(lines, last_row_idx, new_row)
}

#' Replace an existing skill row in AGENTS.md lines
#'
#' @param row_idx (`integer(1)`) Index of the row to replace.
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_replace_row <- function(lines, row_idx, new_row) {
  lines[[row_idx]] <- new_row
  lines
}

#' Append a new ## Skills section to AGENTS.md lines
#'
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_append_section <- function(lines, new_row) {
  c(lines, .make_skills_section(new_row))
}

#' Insert a skills table after the ## Skills heading in AGENTS.md lines
#'
#' @param section_idx (`integer(1)`) Index of the `## Skills` heading line.
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_insert_table <- function(lines, section_idx, new_row) {
  .lines_insert_after(lines, section_idx, .make_skills_table(new_row))
}

#' Append a skill row after the last table row in AGENTS.md lines
#'
#' @param last_row_idx (`integer(1)`) Index of the current last table row.
#' @inheritParams .shared-params
#' @returns (`character`) Updated lines.
#' @keywords internal
.agents_lines_append_row <- function(lines, last_row_idx, new_row) {
  .lines_insert_after(lines, last_row_idx, new_row)
}

#' Build a markdown table row for a skill
#'
#' @inheritParams .shared-params
#' @returns (`character(1)`) A markdown table row string.
#' @keywords internal
.make_skill_row <- function(trigger, save_as, call = caller_env()) {
  trigger <- stbl::to_character_scalar(trigger, call = call)
  paste0("| ", trigger, " | @", save_as, " |")
}

#' Build the header and data rows for a Skills markdown table
#'
#' @param row (`character(1)`) A pre-built skill row, e.g. from
#'   [.make_skill_row()].
#' @returns (`character`) Lines comprising the blank spacer, table header,
#'   separator, and data row.
#' @keywords internal
.make_skills_table <- function(row) {
  c("", "| Triggers | Path |", "|----------|------|", row)
}

#' Build a complete ## Skills section with a table
#'
#' @param row (`character(1)`) A pre-built skill row, e.g. from
#'   [.make_skill_row()].
#' @returns (`character`) Lines comprising the section heading and table.
#' @keywords internal
.make_skills_section <- function(row) {
  c("", "## Skills", .make_skills_table(row))
}

#' Find the line index of an existing skill row in AGENTS.md
#'
#' @inheritParams .shared-params
#' @returns (`integer(1)`) Index of the first matching line, or `integer()`.
#' @keywords internal
.find_skill_row_idx <- function(agents_lines, save_as) {
  .find_pattern_idx(agents_lines, stringr::fixed(paste0("@", save_as)))
}

#' Find the line index of the ## Skills section heading in AGENTS.md
#'
#' @inheritParams .shared-params
#' @returns (`integer(1)`) Index of the `## Skills` heading, or `integer()`.
#' @keywords internal
.find_skills_section_idx <- function(agents_lines) {
  .find_pattern_idx(agents_lines, "^## Skills")
}
