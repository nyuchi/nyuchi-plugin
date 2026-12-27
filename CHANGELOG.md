# Changelog

## [Unreleased]

### Added

- A privacy policy link, and CI checks for plugin validation and version bumps.

### Changed

- The plugin asks for the API key itself (`userConfig`) instead of reading
  `NYUCHI_CLIENT_ID` and `NYUCHI_CLIENT_SECRET`. If you set those, run
  `/plugin configure nyuchi@nyuchi` once.

### Added

- The `nyuchi` plugin, moved from nyuchi-mcp, with two skills from nyuchi-skills (#1).

### Fixed

- The credential guard now covers shell commands and notebooks, lets you remove
  a leaked key or list the credentials file in `.gitignore`, and matches the real
  key shape.
- The missing-key warning is shown to the user and no longer suggests
  `nyuchi login`, which the MCP server does not read.
