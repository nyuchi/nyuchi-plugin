---
description: Ask the Nyuchi API a question (search, read the docs, run a read operation)
argument-hint: <what you want from the Nyuchi API>
---

Answer this from the Nyuchi API using the nyuchi MCP tools: $ARGUMENTS

Use `search` to find the operation, `documentation` for its parameters, then `execute` (reads only). Report what the API returned and which operation you ran. If a call is refused (401, 403, 429), say what the error means and stop; offer OAuth reconnection on 401; never request or print credentials.
