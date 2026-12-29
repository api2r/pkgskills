test_that("use_skill_news() installs skill at correct path (#106)", {
  proj_dir <- local_pkg()
  suppressMessages(use_skill_news(open = FALSE))
  expect_true(
    fs::file_exists(fs::path(proj_dir, ".agents/skills/news/SKILL.md"))
  )
})

test_that("use_skill_news() returns path invisibly (#106)", {
  proj_dir <- local_pkg()
  result <- withVisible(suppressMessages(use_skill_news(open = FALSE)))
  expect_false(result$visible)
  expect_equal(
    fs::path_real(result$value),
    fs::path_real(fs::path(proj_dir, ".agents/skills/news/SKILL.md"))
  )
})
