# Creates a fake installed package that ships skills, and puts its library on
# the library path for the duration of the test. `skills` is a named list of
# lines for `skills/<name>/SKILL.md`; `flat_skills` is a named list of lines for
# `skills/<name>.md`.
local_skill_pkg <- function(
  package = "fakeskills",
  skills = list(),
  flat_skills = list(),
  .local_envir = parent.frame()
) {
  lib <- withr::local_tempdir(.local_envir = .local_envir)
  pkg_dir <- fs::path(lib, package)
  fs::dir_create(pkg_dir)
  writeLines(
    c(
      paste0("Package: ", package),
      "Version: 1.0",
      "Built: R 4.0.0; ; 2020-01-01 00:00:00 UTC; unix"
    ),
    fs::path(pkg_dir, "DESCRIPTION")
  )
  if (length(skills) || length(flat_skills)) {
    fs::dir_create(fs::path(pkg_dir, "skills"))
  }
  for (name in names(skills)) {
    fs::dir_create(fs::path(pkg_dir, "skills", name))
    writeLines(skills[[name]], fs::path(pkg_dir, "skills", name, "SKILL.md"))
  }
  for (name in names(flat_skills)) {
    writeLines(
      flat_skills[[name]],
      fs::path(pkg_dir, "skills", paste0(name, ".md"))
    )
  }
  withr::local_libpaths(lib, action = "prefix", .local_envir = .local_envir)
  invisible(pkg_dir)
}
