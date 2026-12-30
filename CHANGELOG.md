# Changelog

## [Unreleased]

- Declare the verified Nyuchi OAuth authorization, token and dynamic registration endpoints in the portable and Codex packages; test endpoint parity without storing credentials (#5).

- Attribute the plugin to Nyuchi Africa and add verified website, support, privacy and terms links. Use Developer Tools as the listing category.

### Changed

- The MCP uses Nyuchi account OAuth only. The two public skills remain usable without sign-in; developer API keys are a separate direct API workflow (#5).

### Added

- The `nyuchi` plugin, moved from nyuchi-mcp, with two skills from nyuchi-skills (#1).
- A privacy policy link, and CI checks for plugin validation and version bumps.
- Newer skills from nyuchi-skills, with a `check-key.sh` script that proves a key
  works.
- Skills tell plugin users to run `/plugin configure nyuchi@nyuchi`, and
  `check-key.sh` is stricter.

### Fixed

- Skills say what a failed or "Connected" MCP server means before a key is set
  or checked.
- The key options default to empty, so Cowork no longer drops the MCP server for
  referencing an option with no value. Signing in there still needs OAuth on the
  server.
- The guard also blocks the console's `nyuchi-credentials-*.json` download, and
  judges "inside the project" from the project root.
- The credential guard now covers shell commands and notebooks, lets you remove
  a leaked key or list the credentials file in `.gitignore`, and matches the real
  key shape.
- The missing-key warning is shown to the user and no longer suggests
  `nyuchi login`, which the MCP server does not read.
