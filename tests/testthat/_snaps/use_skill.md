# use_skill() emits a message (#6, #81)

    Code
      use_skill("pkgskills:create-issue", data = list(owner = "testowner", repo = "testrepo",
        repo_id = "R_test", issue_types = list()), overwrite = TRUE, open = FALSE)
    Message <pkgskills-message-ai_implementation-skill>
      Skill '.agents/skills/create-issue/SKILL.md' installed.

# use_skill() errors when overwrite = FALSE and file exists (#6)

    Code
      suppressMessages(use_skill("pkgskills:create-issue", data = list(owner = "o",
        repo = "r", repo_id = "id", issue_types = list()), overwrite = FALSE, open = FALSE))
    Condition <pkgskills-error-file_exists>
      Error:
      ! File 'PATH' already exists.

# use_skill() generates front matter for a flat skill without any (#107)

    Code
      use_skill("fakeskills:rough", open = FALSE, overwrite = TRUE)
    Message
      Skill '.agents/skills/rough/SKILL.md' installed.
      Generated front matter (name, description, and trigger) for '.agents/skills/rough/SKILL.md'.
      i Edit the description and metadata: trigger so your agents know when to use this skill.

# use_skill() errors when the package is not installed (#107)

    Code
      use_skill("notarealpkgzz:skill", open = FALSE)
    Condition <pkgskills-error-package_not_found>
      Error:
      ! Package notarealpkgzz is not installed.

# use_skill() errors when the package has no skills (#107)

    Code
      use_skill("emptyskills:skill", open = FALSE)
    Condition <pkgskills-error-no_package_skills>
      Error:
      ! Package emptyskills does not contain any skills.

# use_skill() errors and lists alternatives when the skill is not found (#107)

    Code
      use_skill("fakeskills:missing", open = FALSE)
    Condition <pkgskills-error-skill_not_found>
      Error:
      ! Skill "missing" not found in package fakeskills.
      i Available skills: "a-skill" and "b-skill".

# use_skill() errors when an explicit package source is malformed (#107)

    Code
      use_skill("just-a-name", source_type = "package", open = FALSE)
    Condition <pkgskills-error-invalid_package_source>
      Error:
      ! `source` must have the form "pkgname:skillname".
      x Can't interpret "just-a-name" as a package skill.

