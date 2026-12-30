---
name: nyuchi-get-started
description: "Use to discover the public Nyuchi platform and API, connect the Nyuchi MCP with account sign-in, or set up separate authorized direct API developer access."
license: Apache-2.0
---

# Get started with Nyuchi

This public skill does not require a Nyuchi account, API key or MCP connection. Explore the public API contract at <https://api.nyuchi.com/openapi.json> and documentation at <https://platform.nyuchi.com>.

## Connect the MCP

Add or select the Nyuchi MCP endpoint, <https://mcp.nyuchi.com/mcp>, in the MCP client. Choose Connect or Sign in and complete the Nyuchi account OAuth flow in the browser. The client manages its own token and refresh. ChatGPT, Claude, Codex and Gemini may support different connection flows; use the host's supported OAuth integration, not a static header. Never enter API keys or secrets into the MCP configuration or share credentials in chat.

Use `whoami` to confirm the intended signed-in identity and workspace; show only relevant information. A 401 means reconnect or sign in again; a 403 means access is not authorized. Do not bypass permissions. OAuth discovery or tool discovery alone is not proof of a successful signed-in call. If discovery fails, check both <https://mcp.nyuchi.com/.well-known/oauth-protected-resource/mcp> and <https://mcp.nyuchi.com/.well-known/oauth-protected-resource> for the correct resource and authorization server; do not claim connection success or request a developer key. Public documentation is still available.

## Separate developer workflow (optional)

For code that calls the direct API, follow <https://api.nyuchi.com/AUTH.md>. A workspace manager may issue a scoped developer key in the console if needed. This is not required to use this public skill or to connect the MCP.

In an authorized local development environment only, store credentials outside the project and use the CLI's credential store, `NYUCHI_APPLICATION_CREDENTIALS`, or `NYUCHI_CLIENT_ID` and `NYUCHI_CLIENT_SECRET`. The local helper `scripts/check-key.sh` verifies a direct API key, not an MCP session. Never print, request in chat, commit, or upload credentials or tokens. Rotate or revoke developer keys in the console.
