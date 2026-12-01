---
name: resume-work-package
description: Resume Developer work on a claimed or unclaimed Work Package.
---

# Resume Work Package

## Shared Flagridge Runtime

This Skill uses tools from the **Flagridge Runtime** Desktop Extension.

1. If `flagridge_doctor` is not available: stop with `FLAGRIDGE_RUNTIME_UNAVAILABLE`. Tell the user to install or enable the Flagridge Runtime Desktop Extension.
2. Call `flagridge_doctor`.
3. If Jira is not configured: stop with `JIRA_CONFIG_UNAVAILABLE`. Open Claude Desktop → Settings → Extensions → Flagridge Runtime → Settings. Never request the token in chat.

Allowed tools: common/Jira/project + WP/Developer. Do not start Quality.

Call `flagridge_doctor` then `flagridge_developer_status`. Continue claim → plan → implement → complete.

If Jira is already Done but local evidence/handoff is missing, call `flagridge_developer_complete_recovery_preview`, show the proposed restore, and wait for a separate human approval before `flagridge_developer_complete_recovery_apply`.

Writes require human confirmation (`flagridge_developer_claim` / `flagridge_developer_complete` / `flagridge_developer_complete_recovery_apply` with `confirmation=YES`). Do not immediately apply after showing the plan. Developer complete does not mark Jira Done.
