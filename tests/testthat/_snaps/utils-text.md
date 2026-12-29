# .parse_yaml_front_matter() errors when no delimiters found (#noissue)

    Code
      .parse_yaml_front_matter(lines, "test.md")
    Condition <pkgskills-error-no_front_matter>
      Error:
      ! No YAML front matter found in 'test.md'.

# .parse_yaml_front_matter() errors when only one delimiter found (#noissue)

    Code
      .parse_yaml_front_matter(lines, "test.md")
    Condition <pkgskills-error-no_front_matter>
      Error:
      ! No YAML front matter found in 'test.md'.

