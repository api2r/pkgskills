#' Install the news skill into a project
#'
#' Installs the `news` skill into the project. The installed skill teaches AI
#' agents how to write user-focused `NEWS.md` bullets and when to credit
#' contributors.
#'
#' @inheritParams .shared-params
#' @returns The path to the installed skill file, invisibly.
#' @export
#' @examplesIf interactive()
#'
#'   use_skill_news()
use_skill_news <- function(
  target_dir = ".agents",
  use_skills_subdir = TRUE,
  overwrite = FALSE,
  open = rlang::is_interactive()
) {
  use_skill(
    "pkgskills:news",
    source_type = "package",
    target_dir = target_dir,
    use_skills_subdir = use_skills_subdir,
    overwrite = overwrite,
    open = open
  )
}
