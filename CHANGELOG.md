# Changelog

## [Unreleased]

### Added

- The `nyuchi` plugin, moved from nyuchi-mcp, with two skills from nyuchi-skills (#1).

### Fixed

- The credential guard now covers shell commands and notebooks, lets you remove
  a leaked key or list the credentials file in `.gitignore`, and matches the real
  key shape.
- The missing-key warning is shown to the user and no longer suggests
  `nyuchi login`, which the MCP server does not read.
