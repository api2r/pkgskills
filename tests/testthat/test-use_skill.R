test_that("use_skill() returns path invisibly (#6)", {
  proj_dir <- local_pkg()
  result <- withVisible(
    suppressMessages(
      use_skill(
        "pkgskills:create-issue",
        data = list(
          owner = "testowner",
          repo = "testrepo",
          repo_id = "R_test",
          issue_types = list(list(
            name = "Feature",
            id = "IT_1",
            description = "New stuff"
          ))
        ),
        open = FALSE
      )
    )
  )
  expect_false(result$visible)
  expect_equal(
    fs::path_real(result$value),
    fs::path_real(fs::path(proj_dir, ".agents/skills/create-issue/SKILL.md"))
  )
})

test_that("use_skill() creates file at correct path with use_skills_subdir = TRUE (#6)", {
  proj_dir <- local_pkg()
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "testowner",
        repo = "testrepo",
        repo_id = "R_test",
        issue_types = list(list(
          name = "Feature",
          id = "IT_1",
          description = "New stuff"
        ))
      ),
      open = FALSE
    )
  )
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/create-issue/SKILL.md"))
  )
})

test_that("use_skill() creates file at correct path with use_skills_subdir = FALSE (#6)", {
  proj_dir <- local_pkg()
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "testowner",
        repo = "testrepo",
        repo_id = "R_test",
        issue_types = list(list(
          name = "Feature",
          id = "IT_1",
          description = "New stuff"
        ))
      ),
      use_skills_subdir = FALSE,
      open = FALSE
    )
  )
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/create-issue/SKILL.md"))
  )
})

test_that("use_skill() renders template variables into skill file (#6)", {
  proj_dir <- local_pkg()
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "myowner",
        repo = "myrepo",
        repo_id = "R_myid",
        issue_types = list(
          list(name = "Feature", id = "IT_feat", description = "New features"),
          list(name = "Bug", id = "IT_bug", description = "Broken things")
        )
      ),
      open = FALSE
    )
  )
  content <- readLines(fs::path(
    proj_dir,
    ".agents/skills/create-issue/SKILL.md"
  ))
  expect_true(any(grepl("myowner", content)))
  expect_true(any(grepl("myrepo", content)))
  expect_true(any(grepl("R_myid", content)))
  expect_true(any(grepl("IT_feat", content)))
  expect_true(any(grepl("IT_bug", content)))
})

test_that("use_skill() emits a message (#6, #81)", {
  local_pkg()
  stbl::expect_pkg_message_snapshot(
    {
      use_skill(
        "pkgskills:create-issue",
        data = list(
          owner = "testowner",
          repo = "testrepo",
          repo_id = "R_test",
          issue_types = list()
        ),
        overwrite = TRUE,
        open = FALSE
      )
    },
    "pkgskills",
    "ai_implementation",
    "skill"
  )
})

test_that("use_skill() upserts into AGENTS.md when it exists (#6)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c(
      "## Skills",
      "",
      "| Triggers | Path |",
      "|----------|------|"
    )
  )
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "o",
        repo = "r",
        repo_id = "id",
        issue_types = list()
      ),
      open = FALSE
    )
  )
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_true(any(grepl("create GitHub issues", content)))
  expect_true(any(grepl(
    "@.agents/skills/create-issue/SKILL.md",
    content,
    fixed = TRUE
  )))
})

test_that("use_skill() creates ## Skills section in AGENTS.md if missing (#6)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c(
      "# My Project",
      "",
      "Some content."
    )
  )
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "o",
        repo = "r",
        repo_id = "id",
        issue_types = list()
      ),
      open = FALSE
    )
  )
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_true(any(grepl("^## Skills", content)))
  expect_true(any(grepl("create GitHub issues", content)))
})

test_that("use_skill() updates trigger for existing row in AGENTS.md (#6)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c(
      "## Skills",
      "",
      "| Triggers | Path |",
      "|----------|------|",
      "| old trigger | @.agents/skills/create-issue/SKILL.md |"
    )
  )
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "o",
        repo = "r",
        repo_id = "id",
        issue_types = list()
      ),
      open = FALSE
    )
  )
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_false(any(grepl("old trigger", content)))
  expect_true(any(grepl("create GitHub issues", content)))
})

test_that("use_skill() does not touch AGENTS.md when it does not exist (#6)", {
  proj_dir <- local_pkg()
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "o",
        repo = "r",
        repo_id = "id",
        issue_types = list()
      ),
      open = FALSE
    )
  )
  expect_false(fs::file_exists(fs::path(proj_dir, "AGENTS.md")))
})

test_that("use_skill() errors when overwrite = FALSE and file exists (#6)", {
  proj_dir <- local_pkg()
  existing_path <- fs::path(proj_dir, ".agents/skills/create-issue/SKILL.md")
  fs::dir_create(fs::path_dir(existing_path))
  writeLines("original content", existing_path)
  existing_path <- fs::path_real(existing_path)
  stbl::expect_pkg_error_snapshot(
    {
      suppressMessages(
        use_skill(
          "pkgskills:create-issue",
          data = list(
            owner = "o",
            repo = "r",
            repo_id = "id",
            issue_types = list()
          ),
          overwrite = FALSE,
          open = FALSE
        )
      )
    },
    "pkgskills",
    "file_exists",
    transform = .transform_path(existing_path)
  )
  expect_equal(readLines(existing_path), "original content")
})

test_that("use_skill() overwrites file when overwrite = TRUE and file exists (#6)", {
  proj_dir <- local_pkg()
  existing_path <- fs::path(proj_dir, ".agents/skills/create-issue/SKILL.md")
  fs::dir_create(fs::path_dir(existing_path))
  writeLines("original content", existing_path)
  suppressMessages(
    use_skill(
      "pkgskills:create-issue",
      data = list(
        owner = "o",
        repo = "r",
        repo_id = "id",
        issue_types = list()
      ),
      overwrite = TRUE,
      open = FALSE
    )
  )
  content <- readLines(existing_path)
  expect_false(identical(content, "original content"))
  expect_true(any(grepl("Create a GitHub issue", content)))
})

test_that("use_skill() errors on non-scalar skill (#6)", {
  stbl::expect_pkg_error_classes(
    use_skill(c("a", "b"), data = list(), open = FALSE),
    "stbl",
    "non_scalar"
  )
})

test_that("use_skill() errors on non-logical use_skills_subdir (#6)", {
  local_pkg()
  stbl::expect_pkg_error_classes(
    use_skill(
      "pkgskills:create-issue",
      data = list(),
      use_skills_subdir = "yes",
      open = FALSE
    ),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("use_skill() errors on non-logical overwrite (#6)", {
  local_pkg()
  stbl::expect_pkg_error_classes(
    use_skill(
      "pkgskills:create-issue",
      data = list(),
      overwrite = "yes",
      open = FALSE
    ),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("use_skill() generates front matter for a file without any (#103)", {
  proj_dir <- local_pkg()
  tmp <- withr::local_tempdir()
  src <- fs::path(tmp, "my-notes.md")
  writeLines(c("# Notes on things", "Just content."), src)
  msgs <- testthat::capture_messages(use_skill(src, open = FALSE))
  expect_match(msgs, "Generated front matter", all = FALSE)
  installed <- readLines(
    fs::path(proj_dir, ".agents/skills/my-notes/SKILL.md")
  )
  expect_identical(installed[[2]], "name: my-notes")
  expect_identical(installed[[3]], "description: \"Notes on things\"")
  expect_true("  trigger: \"Notes on things\"" %in% installed)
})

test_that("use_skill() adds a missing name to a file using its folder name (#103)", {
  proj_dir <- local_pkg()
  src <- withr::local_tempdir()
  fs::dir_create(fs::path(src, "folder-skill"))
  writeLines(
    c("---", "description: A skill", "---", "# Content"),
    fs::path(src, "folder-skill", "SKILL.md")
  )
  suppressMessages(use_skill(fs::path(src, "folder-skill"), open = FALSE))
  installed <- readLines(
    fs::path(proj_dir, ".agents/skills/folder-skill/SKILL.md")
  )
  expect_true("name: folder-skill" %in% installed)
})

test_that("use_skill() adds a missing description to a file (#103)", {
  proj_dir <- local_pkg()
  tmp <- withr::local_tempdir()
  src <- fs::path(tmp, "plain.md")
  writeLines(c("---", "name: my-skill", "---", "# Content"), src)
  suppressMessages(use_skill(src, open = FALSE))
  installed <- readLines(fs::path(proj_dir, ".agents/skills/my-skill/SKILL.md"))
  expect_true("description: \"Content\"" %in% installed)
})

test_that("use_skill() generates front matter for a URL without any (#103)", {
  proj_dir <- local_pkg()
  local_mocked_bindings(
    .read_url_lines = function(url) c("# Remote skill", "Body")
  )
  suppressMessages(
    use_skill(
      "https://example.com/skills/remote-skill/SKILL.md?raw=1",
      open = FALSE
    )
  )
  installed <- readLines(
    fs::path(proj_dir, ".agents/skills/remote-skill/SKILL.md")
  )
  expect_true("name: remote-skill" %in% installed)
})

test_that(".default_skill_name() uses the folder for SKILL.md, else the file stem (#103)", {
  expect_identical(.default_skill_name("a/b/SKILL.md"), "b")
  expect_identical(.default_skill_name("a/b/other.md"), "other")
})

test_that("use_skill() errors when a file source does not exist (#103)", {
  local_pkg()
  stbl::expect_pkg_error_classes(
    use_skill("nonexistent.md", source_type = "file", open = FALSE),
    "pkgskills",
    "skill_not_found"
  )
})

test_that("use_skill() installs a skill from a folder, using the folder name (#103)", {
  proj_dir <- local_pkg()
  src <- withr::local_tempdir()
  fs::dir_create(fs::path(src, "my-skill"))
  writeLines(
    c("---", "description: Does things", "---", "# Body"),
    fs::path(src, "my-skill", "SKILL.md")
  )
  suppressMessages(use_skill(fs::path(src, "my-skill"), open = FALSE))
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/my-skill/SKILL.md"))
  )
})

test_that("use_skill() accepts an fs_path source and does not render without data (#103)", {
  proj_dir <- local_pkg()
  src <- withr::local_tempfile(fileext = ".md")
  writeLines(
    c("---", "name: raw-skill", "description: Raw", "---", "{{{keep}}}"),
    src
  )
  suppressMessages(use_skill(fs::path(src), open = FALSE))
  content <- readLines(fs::path(proj_dir, ".agents/skills/raw-skill/SKILL.md"))
  expect_true("{{{keep}}}" %in% content)
})

test_that("use_skill() renders file sources when data is supplied (#103)", {
  proj_dir <- local_pkg()
  src <- withr::local_tempfile(fileext = ".md")
  writeLines(
    c("---", "name: tmpl-skill", "description: T", "---", "Hi {{{who}}}"),
    src
  )
  suppressMessages(
    use_skill(src, data = list(who = "there"), open = FALSE)
  )
  content <- readLines(fs::path(proj_dir, ".agents/skills/tmpl-skill/SKILL.md"))
  expect_true("Hi there" %in% content)
})

test_that("use_skill() installs from a URL (#103)", {
  proj_dir <- local_pkg()
  local_mocked_bindings(
    .read_url_lines = function(url) {
      expect_identical(
        url,
        "https://raw.githubusercontent.com/o/r/main/s/SKILL.md"
      )
      c("---", "name: url-skill", "description: From URL", "---", "# Body")
    }
  )
  suppressMessages(
    use_skill("https://github.com/o/r/blob/main/s/SKILL.md", open = FALSE)
  )
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/url-skill/SKILL.md"))
  )
})

test_that("use_skill() errors when a URL cannot be read (#103)", {
  local_pkg()
  local_mocked_bindings(
    .read_url_lines = function(url) stop("no network")
  )
  stbl::expect_pkg_error_classes(
    use_skill("https://example.com/SKILL.md", open = FALSE),
    "pkgskills",
    "url_read_failed"
  )
})

test_that("use_skill() respects an explicit source_type (#103)", {
  proj_dir <- local_pkg()
  suppressMessages(use_skill(
    "pkgskills:r-code",
    source_type = "package",
    open = FALSE
  ))
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/r-code/SKILL.md"))
  )
})

test_that("use_skill() adds the target directory to .Rbuildignore (#105)", {
  proj_dir <- local_pkg()
  suppressMessages(use_skill("pkgskills:github", open = FALSE))
  expect_true(
    any(grepl("agents", readLines(fs::path(proj_dir, ".Rbuildignore"))))
  )
})

test_that("use_skill() informs about a legacy .github/skills copy (#105)", {
  proj_dir <- local_pkg()
  legacy <- fs::path(proj_dir, ".github/skills/github/SKILL.md")
  fs::dir_create(fs::path_dir(legacy))
  writeLines("old", legacy)
  suppressMessages(expect_message(
    use_skill("pkgskills:github", open = FALSE),
    class = "pkgskills-message-ai_implementation-legacy_skill"
  ))
  expect_true(fs::file_exists(legacy))
})

test_that("use_skill() does not warn about legacy when target_dir is .github (#105)", {
  proj_dir <- local_pkg()
  suppressMessages(use_skill(
    "pkgskills:github",
    target_dir = ".github",
    open = FALSE
  ))
  msgs <- character()
  withCallingHandlers(
    use_skill(
      "pkgskills:github",
      target_dir = ".github",
      overwrite = TRUE,
      open = FALSE
    ),
    message = function(m) {
      msgs <<- c(msgs, class(m))
      invokeRestart("muffleMessage")
    }
  )
  expect_false("pkgskills-message-ai_implementation-legacy_skill" %in% msgs)
})

test_that("use_skill() moves a legacy AGENTS.md row to the new path (#105)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c(
      "## Skills",
      "",
      "| Triggers | Path |",
      "|----------|------|",
      "| from github | @.github/skills/github/SKILL.md |"
    )
  )
  suppressMessages(use_skill("pkgskills:github", open = FALSE))
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_false(any(grepl(".github/skills", content, fixed = TRUE)))
  expect_identical(
    sum(grepl("@.agents/skills/github", content, fixed = TRUE)),
    1L
  )
})

test_that(".skill_trigger() prefers metadata, then trigger, then description (#101)", {
  expect_identical(
    .skill_trigger(c("description: d", "metadata:", "  trigger: \"t\"")),
    "t"
  )
  expect_identical(.skill_trigger(c("trigger: old", "description: d")), "old")
  expect_identical(.skill_trigger(c("description: d")), "d")
})

test_that(".normalize_skill_url() leaves other URLs alone (#103)", {
  expect_identical(
    .normalize_skill_url("https://example.com/a/SKILL.md"),
    "https://example.com/a/SKILL.md"
  )
})

test_that(".detect_skill_source_type() classifies sources (#103)", {
  expect_identical(.detect_skill_source_type("https://a.b/c"), "url")
  expect_identical(.detect_skill_source_type(tempdir()), "file")
  expect_identical(.detect_skill_source_type("pkgskills:r-code"), "package")
})

test_that(".upsert_agents_skill() creates table when ## Skills has no table (#6)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c("# Project", "", "## Skills", "", "No table here.")
  )
  .upsert_agents_skill("my trigger", ".agents/skills/test/SKILL.md")
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_true(any(grepl("\\| Triggers \\| Path \\|", content)))
  expect_true(any(grepl("my trigger", content)))
})

test_that(".upsert_agents_skill() appends row after non-terminal table (#6)", {
  proj_dir <- local_pkg(
    "AGENTS.md" = c(
      "## Skills",
      "",
      "| Triggers | Path |",
      "|----------|------|",
      "| existing skill | @.agents/skills/other/SKILL.md |",
      "",
      "## Other section"
    )
  )
  .upsert_agents_skill("new skill", ".agents/skills/new/SKILL.md")
  content <- readLines(fs::path(proj_dir, "AGENTS.md"))
  expect_true(any(grepl("new skill", content)))
  expect_true(any(grepl("existing skill", content)))
})

test_that(".upsert_agents_skill() returns NULL invisibly when AGENTS.md absent (#6)", {
  proj_dir <- local_pkg()
  result <- withVisible(
    .upsert_agents_skill("my trigger", ".agents/skills/test/SKILL.md")
  )
  expect_false(result$visible)
  expect_null(result$value)
})

test_that("use_skill() opens the skill file when open = TRUE (#103)", {
  local_pkg()
  opened <- NULL
  local_mocked_bindings(
    edit_file = function(path, ...) opened <<- path,
    .package = "usethis"
  )
  suppressMessages(use_skill("pkgskills:github", open = TRUE))
  expect_match(opened, "skills/github/SKILL.md$")
})

test_that(".detect_skill_source_type() recognizes package skill sources (#107)", {
  expect_identical(.detect_skill_source_type("usethis:arg-checking"), "package")
  expect_identical(.detect_skill_source_type("my.pkg:some-skill"), "package")
})

test_that(".detect_skill_source_type() does not mistake other sources for packages (#107)", {
  expect_identical(.detect_skill_source_type("https://a.b/c"), "url")
  expect_identical(.detect_skill_source_type("C:/skills/my-skill"), "file")
  expect_identical(.detect_skill_source_type("C:\\skills\\my-skill"), "file")
  expect_identical(.detect_skill_source_type("r-code"), "file")
  expect_identical(.detect_skill_source_type("pkg::skill"), "file")
  expect_identical(.detect_skill_source_type("pkg:dir/skill"), "file")
})

test_that(".detect_skill_source_type() prefers an existing file over a package source (#107)", {
  skip_on_os("windows")
  withr::local_dir(withr::local_tempdir())
  fs::dir_create("pkg:skill")
  expect_identical(.detect_skill_source_type("pkg:skill"), "file")
})

test_that("use_skill() installs a skill with the standard layout (#107)", {
  local_skill_pkg(
    skills = list(
      "my-skill" = c(
        "---",
        "name: my-skill",
        "description: Does a thing.",
        "metadata:",
        "  trigger: \"do the thing\"",
        "---",
        "",
        "Body."
      )
    )
  )
  proj_dir <- local_pkg("AGENTS.md" = c("# Project", "", "## Skills"))
  suppressMessages(use_skill("fakeskills:my-skill", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/my-skill/SKILL.md")),
    c(
      "---",
      "name: my-skill",
      "description: Does a thing.",
      "metadata:",
      "  trigger: \"do the thing\"",
      "---",
      "",
      "Body."
    )
  )
  expect_match(
    readLines(fs::path(proj_dir, "AGENTS.md")),
    "| do the thing | @.agents/skills/my-skill/SKILL.md |",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("use_skill() installs a flat-layout skill with front matter intact (#107)", {
  local_skill_pkg(
    flat_skills = list(
      "flat-skill" = c(
        "---",
        "name: flat-skill",
        "description: A flat skill.",
        "---",
        "Body."
      )
    )
  )
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:flat-skill", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/flat-skill/SKILL.md")),
    c("---", "name: flat-skill", "description: A flat skill.", "---", "Body.")
  )
})

test_that("use_skill() prefers the standard layout over the flat layout (#107)", {
  local_skill_pkg(
    skills = list(
      "dup" = c("---", "name: dup", "description: Folder.", "---")
    ),
    flat_skills = list(
      "dup" = c("---", "name: dup", "description: Flat.", "---")
    )
  )
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:dup", open = FALSE))
  expect_match(
    readLines(fs::path(proj_dir, ".agents/skills/dup/SKILL.md")),
    "Folder.",
    all = FALSE
  )
})

test_that("use_skill() generates front matter for a flat skill without any (#107)", {
  local_skill_pkg(
    flat_skills = list(
      "rough" = c("# Rough skill title", "", "Some guidance.")
    )
  )
  proj_dir <- local_pkg("AGENTS.md" = c("# Project", "", "## Skills"))
  expect_snapshot(use_skill("fakeskills:rough", open = FALSE, overwrite = TRUE))
  suppressMessages(
    expect_message(
      use_skill("fakeskills:rough", open = FALSE, overwrite = TRUE),
      class = "pkgskills-message-ai_implementation-front_matter_generated"
    )
  )
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/rough/SKILL.md")),
    c(
      "---",
      "name: rough",
      "description: \"Rough skill title\"",
      "metadata:",
      "  trigger: \"Rough skill title\"",
      "---",
      "",
      "# Rough skill title",
      "",
      "Some guidance."
    )
  )
  expect_match(
    readLines(fs::path(proj_dir, "AGENTS.md")),
    "| Rough skill title | @.agents/skills/rough/SKILL.md |",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("use_skill() falls back to the skill name when there is no heading (#107)", {
  local_skill_pkg(flat_skills = list("plain" = c("Just text.")))
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:plain", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/plain/SKILL.md"))[1:5],
    c(
      "---",
      "name: plain",
      "description: \"plain\"",
      "metadata:",
      "  trigger: \"plain\""
    )
  )
})

test_that("use_skill() adds missing name and description to partial front matter (#107)", {
  local_skill_pkg(
    flat_skills = list(
      "partial" = c("---", "license: MIT", "---", "", "# Partial title")
    )
  )
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:partial", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/partial/SKILL.md")),
    c(
      "---",
      "license: MIT",
      "name: partial",
      "description: \"Partial title\"",
      "---",
      "",
      "# Partial title"
    )
  )
})

test_that("use_skill() escapes quotes in generated front matter (#107)", {
  local_skill_pkg(flat_skills = list("quoted" = c("# Say \"hi\"")))
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:quoted", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/quoted/SKILL.md"))[3],
    "description: \"Say \\\"hi\\\"\""
  )
})

test_that("use_skill() only renders package skills when data is supplied (#107)", {
  local_skill_pkg(
    skills = list(
      "tmpl" = c("---", "name: tmpl", "description: x", "---", "Hi {{who}}.")
    )
  )
  proj_dir <- local_pkg()
  suppressMessages(use_skill("fakeskills:tmpl", open = FALSE))
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/tmpl/SKILL.md"))[5],
    "Hi {{who}}."
  )
  suppressMessages(
    use_skill(
      "fakeskills:tmpl",
      data = list(who = "you"),
      overwrite = TRUE,
      open = FALSE
    )
  )
  expect_identical(
    readLines(fs::path(proj_dir, ".agents/skills/tmpl/SKILL.md"))[5],
    "Hi you."
  )
})

test_that("use_skill() installs a skill from a real installed package (#107)", {
  skip_if_not_installed("usethis")
  skip_if(
    !fs::file_exists(fs::path_package("usethis", "skills", "arg-checking.md")),
    "installed usethis does not ship skills"
  )
  proj_dir <- local_pkg()
  suppressMessages(use_skill("usethis:arg-checking", open = FALSE))
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/arg-checking/SKILL.md"))
  )
})

test_that("use_skill() installs pkgskills' own skills from a package source (#107)", {
  proj_dir <- local_pkg()
  suppressMessages(use_skill("pkgskills:r-code", open = FALSE))
  expect_match(
    readLines(fs::path(proj_dir, ".agents/skills/r-code/SKILL.md")),
    "name: r-code",
    all = FALSE
  )
})

test_that("use_skill() errors when the package is not installed (#107)", {
  local_pkg()
  stbl::expect_pkg_error_snapshot(
    use_skill("notarealpkgzz:skill", open = FALSE),
    "pkgskills",
    "package_not_found"
  )
})

test_that("use_skill() errors when the package has no skills (#107)", {
  local_skill_pkg("emptyskills")
  local_pkg()
  stbl::expect_pkg_error_snapshot(
    use_skill("emptyskills:skill", open = FALSE),
    "pkgskills",
    "no_package_skills"
  )
})

test_that("use_skill() errors and lists alternatives when the skill is not found (#107)", {
  local_skill_pkg(
    skills = list(
      "a-skill" = c("---", "name: a-skill", "description: x", "---")
    ),
    flat_skills = list("b-skill" = c("Text."))
  )
  local_pkg()
  stbl::expect_pkg_error_snapshot(
    use_skill("fakeskills:missing", open = FALSE),
    "pkgskills",
    "skill_not_found"
  )
})

test_that("use_skill() errors when an explicit package source is malformed (#107)", {
  local_pkg()
  stbl::expect_pkg_error_snapshot(
    use_skill("just-a-name", source_type = "package", open = FALSE),
    "pkgskills",
    "invalid_package_source"
  )
})
