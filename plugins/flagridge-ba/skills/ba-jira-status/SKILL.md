---
name: ba-jira-status
description: Read-only BA/Jira status for an Epic (canonical stories, superseded, handoff).
---

# BA Status

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.
4. If `.project` is missing: `flagridge_project_init_preview`, wait for approval, then `flagridge_project_init_apply` with `confirmation=YES`.

Allowed tools: common/Jira/project + BA status. Do not apply. Do not start Architect.

Call MCP:

- `flagridge_doctor`
- `flagridge_ba_status` with `epic`

Read-only. No confirmation.
