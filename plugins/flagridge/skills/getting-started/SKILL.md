---
name: getting-started
description: "First steps with Flagridge: check the install, create a project, and start with the right role. Use when the user asks how to start with Flagridge or whether Flagridge is working."
---

# Getting started with Flagridge

1. Call `flagridge_doctor` with the repository path. Report `build.version`, `approval.mode` and any `errors`. If the tool is missing, the Runtime is not connected in this client: in Claude Code, Claude Desktop Code and Cowork it comes from the `flagridge-runtime` plugin (a dependency of `flagridge`); in Claude Desktop Chat it comes from the separate `flagridge-runtime.mcpb`.
2. If the repository has no `.project`, call `flagridge_project_init_preview` and show the user the file. Applying it is a protected action: the user approves it in the client's own approval dialog. With `approval.mode` `no-dialog` (Claude Desktop Chat, Cowork and the Code tab) protected actions are not executed there: the user applies them from the Claude Code CLI in a terminal.
3. Start with a role skill: `flagridge-ba:local-workflow` for a business request, then `flagridge-architect:local-workflow`, `flagridge-developer:local-workflow`, `flagridge-quality:local-workflow`.

Jira is optional. Everything above works locally without it.
