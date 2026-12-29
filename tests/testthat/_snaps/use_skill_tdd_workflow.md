# use_skill_tdd_workflow() emits messages (#11, #52, #97)

    Code
      expect_message(use_skill_tdd_workflow(overwrite = TRUE, open = FALSE), class = "pkgskills-message-ai_implementation-skill")
    Message <pkgskills-message-shared_file-test_conditions>
      'tests/testthat/test-aaa-conditions.R' created or updated.

# use_skill_tdd_workflow() errors when Package field is absent (#11)

    Code
      use_skill_tdd_workflow(open = FALSE)
    Condition <pkgskills-error-no_package_field>
      Error in `use_skill_tdd_workflow()`:
      ! No Package field found in 'DESCRIPTION'.

