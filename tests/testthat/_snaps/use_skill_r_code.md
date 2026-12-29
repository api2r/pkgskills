# use_skill_r_code() emits messages (#19, #81)

    Code
      expect_message(use_skill_r_code(overwrite = TRUE, open = FALSE), class = "pkgskills-message-ai_implementation-skill")
    Message <pkgskills-message-shared_file-conditions>
      'R/aaa-conditions.R' created or updated.
      i Use `.pkg_abort()` for package errors. Add more error helpers here as your package grows.

