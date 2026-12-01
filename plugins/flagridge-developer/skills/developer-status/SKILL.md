---
name: developer-status
description: Read-only Developer status for a Work Package (local id or Jira key).
---

# Developer Status

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.

Allowed tools: common/Jira/project + WP/Developer status. Do not start Quality.

Call MCP:

- `flagridge_doctor`
- `flagridge_developer_status` with `workPackage`

Read-only. No confirmation. Status reports persisted `claim.state` separately from `implementationState` and `readyForQuality`. It may include `jiraStatus`, `availableTransitions`, completion evidence paths, and Quality handoff presence. Do not expose credentials. Do not treat Jira Done as Developer-complete success.
