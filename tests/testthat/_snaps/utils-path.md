# .path_proj_save_as() errors when file exists and overwrite = FALSE (#noissue)

    Code
      .path_proj_save_as("output.md", overwrite = FALSE)
    Condition <pkgskills-error-file_exists>
      Error:
      ! File 'PATH' already exists.

# .check_path_writable() errors when file exists and overwrite = FALSE (#noissue)

    Code
      .check_path_writable(tmp, overwrite = FALSE)
    Condition <pkgskills-error-file_exists>
      Error:
      ! File 'PATH' already exists.

