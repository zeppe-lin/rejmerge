# rejmerge

## 5.48.0

- Preserve rejected objects without an installed counterpart instead of
  deleting the only remaining copy. Report these paths for manual review.
- Treat dangling symbolic links as existing objects and compare links as
  links rather than their regular-file targets.
- Preserve rejected files and directories during dry runs.
- Handle filenames containing spaces without shell word splitting.
- Replace Makefiles with Meson, configure installation and package state
  paths, and integrate identity-independent regression tests and build CI.
- Keep the sample configuration under the package distributor's control.
