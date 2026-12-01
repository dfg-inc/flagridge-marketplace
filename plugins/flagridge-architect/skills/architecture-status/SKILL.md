---
name: architecture-status
description: Read-only Architect/Jira status for an Epic and its work packages.
---

# Architecture Status

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.
4. If `.project` is missing: `flagridge_project_init_preview`, wait for approval, then `flagridge_project_init_apply` with `confirmation=YES`.

Quality runtime unhealthy must not block this read. Do not start Developer.

Call MCP:

- `flagridge_doctor`
- `flagridge_architect_status` with `epic`

Read-only. No confirmation.
