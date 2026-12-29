# use_skill_create_issue() errors when BugReports is absent (#6)

    Code
      use_skill_create_issue(open = FALSE)
    Condition <pkgskills-error-no_bug_reports>
      Error in `use_skill_create_issue()`:
      ! No BugReports field found in 'DESCRIPTION'.
      i Run `usethis::use_github()` to set one up.

# .bug_reports_from_remote() informs about writes (#81, #82)

    Code
      .extract_repo_from_desc()
    Output
      $owner
      [1] "myorg"
      
      $repo
      [1] "mypkg"
      

# use_skill_create_issue() errors when BugReports is not a GitHub URL (#6)

    Code
      use_skill_create_issue(open = FALSE)
    Condition <pkgskills-error-unsupported_bug_reports>
      Error in `use_skill_create_issue()`:
      ! BugReports in 'DESCRIPTION' must be a GitHub issues URL.
      i Run `usethis::use_github()` to set one up.

