# use_skill_document() emits message when aaa-shared_params.R is created (#9, #81)

    Code
      expect_message(use_skill_document(overwrite = TRUE, open = FALSE), class = "pkgskills-message-ai_implementation-skill")

